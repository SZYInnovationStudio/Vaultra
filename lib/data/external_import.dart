import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:archive/archive.dart' hide Sha256;
import 'package:cryptography/cryptography.dart';
import 'package:sodium/sodium_sumo.dart' as sodium;

import '../core/totp.dart';
import 'database.dart';
import 'secret_service.dart';

part 'export_crypto.dart';
part 'export_formats.dart';
part 'migration.dart';

enum ImportSource {
  google,
  lastPass,
  onePassword,
  aegis,
  proton,
  bitwarden,
  ente,
  stratum,
  andOtp,
  raivo,
  twoFas,
  generic,
}

enum ImportProblem {
  format,
  damaged,
  empty,
  passwordRequired,
  password,
  plainAegis,
  plainOnly,
  tooLarge,
  differentBatch,
  repeatedPage,
  unsupported,
  key,
  parameters,
  account,
  uri,
  resources,
}

typedef ImportFailure = ({int row, ImportProblem problem});
typedef _Entry = ({Enrollment otp, String folder});
typedef _Json = Map<String, dynamic>;
typedef _Batch = ({int id, int index, int size});
const _maxRows = 10000;

ImportProblem _problem(Object error) => switch (error) {
  ImportProblem p => p,
  Issue.key => ImportProblem.key,
  Issue.parameters => ImportProblem.parameters,
  Issue.account => ImportProblem.account,
  Issue.uri => ImportProblem.uri,
  Issue.unsupported => ImportProblem.unsupported,
  _ => ImportProblem.damaged,
};

/// Short-lived, never given to a widget or persisted. Only sealed accounts
/// cross the boundary into the preview, including for multi-image transfers.
class _Decoded {
  final entries = <_Entry>[];
  final failures = <ImportFailure>[];
  _Batch? batch;
  int count = 0;

  void read(int row, _Entry? Function() parse) {
    if (++count > _maxRows) throw ImportProblem.tooLarge;
    try {
      final entry = parse();
      if (entry == null) return;
      final otp = entry.otp;
      decodeKey(otp.secret);
      otp.spec.validate();
      if (otp.account.isEmpty) throw Issue.account;
      if ([
        otp.account,
        otp.issuer,
        entry.folder,
      ].any((s) => s.length > 256 || s.contains(RegExp(r'[\x00-\x1f]')))) {
        throw Issue.parameters;
      }
      entries.add(entry);
    } catch (error) {
      failures.add((row: row, problem: _problem(error)));
    }
  }
}

Future<_Decoded> _decode(
  ImportSource source,
  Uint8List bytes,
  String? password,
) async {
  // Do not let FormatException.source, decoder diagnostics or URIs escape.
  try {
    if (bytes.isEmpty) throw ImportProblem.empty;
    if (bytes.length > maxBackupBytes) throw ImportProblem.tooLarge;
    final decoded = _Decoded();
    await _readExport(decoded, source, bytes, password);
    if (decoded.entries.isEmpty &&
        decoded.failures.isEmpty &&
        decoded.batch == null) {
      throw ImportProblem.empty;
    }
    return decoded;
  } catch (error) {
    throw _problem(error);
  }
}

class ImportPage {
  const ImportPage._(this.accounts, this.failures, this._batch, this._count);
  final List<Account> accounts;
  final List<ImportFailure> failures;
  final _Batch? _batch;
  final int _count;

  static Future<ImportPage> read(
    SecretService secrets,
    ImportSource source,
    Uint8List bytes, {
    String? password,
  }) async {
    final decoded = await Isolate.run(() => _decode(source, bytes, password));
    final accounts = <Account>[];
    for (final entry in decoded.entries) {
      final id = newId(), otp = entry.otp;
      accounts.add(
        Account(
          id: id,
          account: otp.account,
          issuer: otp.issuer,
          folder: entry.folder,
          algorithm: otp.spec.algorithm.name,
          digits: otp.spec.digits,
          period: otp.spec.period,
          sealedKey: await secrets.protect(id, otp.secret),
          favorite: false,
          pinned: false,
          uses: 0,
        )..validate(),
      );
    }
    return ImportPage._(
      accounts,
      decoded.failures,
      decoded.batch,
      decoded.count,
    );
  }
}

class ImportBatch {
  final _pages = <int, ImportPage>{};
  int get received => _pages.length;
  int get total => _pages.isEmpty ? 0 : _pages.values.first._batch?.size ?? 1;
  bool get complete => received > 0 && received == total;

  void add(ImportPage page) {
    final batch = page._batch;
    if (_pages.isNotEmpty) {
      final first = _pages.values.first._batch;
      if (first == null ||
          batch == null ||
          first.id != batch.id ||
          first.size != batch.size) {
        throw ImportProblem.differentBatch;
      }
      if (_pages.containsKey(batch.index)) throw ImportProblem.repeatedPage;
    }
    if (_pages.values.fold(page._count, (n, p) => n + p._count) > _maxRows) {
      throw ImportProblem.tooLarge;
    }
    _pages[batch?.index ?? 0] = page;
  }

  Future<ImportPreview> preview(SecretService secrets, List<Account> current) {
    if (!complete) throw ImportProblem.differentBatch;
    final accounts = <Account>[], failures = <ImportFailure>[];
    var offset = 0;
    for (var i = 0; i < total; i++) {
      final page = _pages[i]!;
      accounts.addAll(page.accounts);
      for (final failure in page.failures) {
        failures.add((row: failure.row + offset, problem: failure.problem));
      }
      offset += page._count;
    }
    return ImportPreview.prepare(secrets, current, accounts, failures);
  }
}

class ImportPreview {
  ImportPreview._(this.unique, this.existing, this.repeated, this.failures);
  final List<Account> unique;
  final Set<String> existing;
  final int repeated;
  final List<ImportFailure> failures;

  int skipped(bool replace) => repeated + (replace ? 0 : existing.length);
  List<Account> selected(bool replace) =>
      replace ? unique : unique.where((a) => !existing.contains(a.id)).toList();

  static Future<ImportPreview> prepare(
    SecretService secrets,
    List<Account> current,
    List<Account> incoming, [
    List<ImportFailure> failures = const [],
  ]) async {
    final local = <String>{}, seen = <String>{}, existing = <String>{};
    final unique = <Account>[];
    for (final item in current) {
      local.add(await secrets.tokenIdentity(item));
    }
    for (final item in incoming) {
      final identity = await secrets.tokenIdentity(item);
      if (!seen.add(identity)) continue;
      if (local.contains(identity)) existing.add(item.id);
      unique.add(item);
    }
    return ImportPreview._(
      unique,
      existing,
      incoming.length - unique.length,
      failures,
    );
  }
}
