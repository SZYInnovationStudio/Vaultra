import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show AppExitType;

import 'package:crypto/crypto.dart' as hashes;
import 'package:cryptography/cryptography.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pub_semver/pub_semver.dart';

import 'device.dart';

const appVersion = '1.6.2', appBuild = 10;
const _repository = 'SZYInnovationStudio/Vaultra';
const _manifest = 'vaultra-update.json';
const _updateKey = 'X9lrBnz/JsBIHI5H0CGeuiLiOS1bTDJ8P/lJazLTIt8=';
const _maxPackage = 512 * 1024 * 1024;

enum UpdateTarget {
  android('android.apk'),
  setup('windows-amd64-setup.exe'),
  portable('windows-amd64-portable.zip');

  const UpdateTarget(this.suffix);
  final String suffix;
  static UpdateTarget get current {
    if (Platform.isAndroid) return android;
    final dir = p.dirname(Platform.resolvedExecutable);
    return File(p.join(dir, 'installed.marker')).existsSync() &&
            File(p.join(dir, 'unins000.exe')).existsSync()
        ? setup
        : portable;
  }
}

enum UpdateIssue { invalid, canceled, missing, network, installation }

enum InstallResult { launched, permission, saved, canceled }

class ReleaseInfo {
  const ReleaseInfo(this.tag, this.notes, this.assets);
  final String tag, notes;
  final Set<String> assets;
  Uri get page => Uri.https('github.com', '/$_repository/releases/tag/$tag');
  Uri asset(String name) =>
      Uri.https('github.com', '/$_repository/releases/download/$tag/$name');
  String fileName(UpdateTarget target) =>
      'Vaultra-${tag.substring(1)}-${target.suffix}';
  bool supports(UpdateTarget target) =>
      assets.containsAll([_manifest, '$_manifest.sig', fileName(target)]);

  String localizedNotes(String locale) {
    final parts = RegExp(
      r'^## (简体中文|繁體中文|English)\s*$',
      multiLine: true,
    ).allMatches(notes).toList();
    var text = notes;
    if (parts.isNotEmpty) {
      final preferred = locale.startsWith('zh')
          ? (locale.contains('TW') ? '繁體中文' : '简体中文')
          : 'English';
      var index = parts.indexWhere((e) => e[1] == preferred);
      if (index < 0 && preferred == '繁體中文') {
        index = parts.indexWhere((e) => e[1] == '简体中文');
      }
      if (index < 0) index = 0;
      text = notes.substring(
        parts[index].end,
        index + 1 < parts.length ? parts[index + 1].start : null,
      );
    }
    // Treat remote notes as plain text. No embedded images, HTML or links.
    return text
        .replaceAll(RegExp(r'^#{1,6} +', multiLine: true), '')
        .replaceAll('`', '')
        .trim();
  }

  static ReleaseInfo? newest(
    Object? response, {
    required bool previews,
    String current = appVersion,
  }) {
    if (response is! List && response is! Map) throw UpdateIssue.invalid;
    var highest = Version.parse(current);
    ReleaseInfo? selected;
    for (final obj in response is List ? response : [response]) {
      if (obj is! Map || obj['draft'] != false || obj['tag_name'] is! String) {
        continue;
      }
      final tag = obj['tag_name'] as String;
      if (tag.length > 96 ||
          !RegExp(r'^v\d+\.\d+\.\d+(-[a-zA-Z0-9.-]+)?$').hasMatch(tag)) {
        continue;
      }
      final Version candidate;
      try {
        candidate = Version.parse(tag.substring(1));
      } on FormatException {
        continue;
      }
      if (!previews && (candidate.isPreRelease || obj['prerelease'] != false)) {
        continue;
      }
      if (candidate <= highest) continue;
      highest = candidate;
      final names = <String>{};
      if (obj['assets'] is List) {
        for (final a in obj['assets'] as List) {
          if (a is Map && a['name'] is String && a['state'] == 'uploaded') {
            names.add(a['name'] as String);
          }
        }
      }
      selected = ReleaseInfo(
        tag,
        obj['body'] is String ? obj['body'] as String : '',
        names,
      );
    }
    return selected;
  }
}

class SignedPackage {
  const SignedPackage._(this.name, this.size, this.sha256, this.target);
  final String name, sha256;
  final int size;
  final UpdateTarget target;

  static Future<SignedPackage> verify(
    ReleaseInfo release,
    UpdateTarget target,
    List<int> data,
    List<int> signature, {
    String publicKey = _updateKey,
  }) async {
    try {
      if (signature.length != 64 || data.length > 32768) {
        throw UpdateIssue.invalid;
      }
      final valid = await Ed25519().verify(
        data,
        signature: Signature(
          signature,
          publicKey: SimplePublicKey(
            base64Decode(publicKey),
            type: KeyPairType.ed25519,
          ),
        ),
      );
      if (!valid) throw UpdateIssue.invalid;
      final manifest = jsonDecode(utf8.decode(data)) as Map;
      if (manifest['tag'] != release.tag ||
          (manifest['build'] as int) <= appBuild) {
        throw UpdateIssue.invalid;
      }
      final name = release.fileName(target);
      final entry = (manifest['assets'] as List).singleWhere(
        (a) => a['name'] == name,
      );
      final size = entry['size'] as int, hash = entry['sha256'] as String;
      if (size < 1 ||
          size > _maxPackage ||
          !RegExp('^[a-f0-9]{64}\$').hasMatch(hash)) {
        throw UpdateIssue.invalid;
      }
      return SignedPackage._(name, size, hash, target);
    } catch (_) {
      throw UpdateIssue.invalid;
    }
  }

  /// Publish only complete verified files. A canceled stream can itself throw
  /// when HttpClient closes its socket, so normalize that case as cancellation.
  Future<void> receive(
    Stream<List<int>> source,
    File file, {
    required bool Function() canceled,
    required void Function(double) progress,
  }) async {
    final partial = File(
      '${file.path}.${DateTime.now().microsecondsSinceEpoch}.part',
    );
    try {
      var total = 0;
      final output = await partial.open(mode: FileMode.write);
      try {
        await for (final chunk in source) {
          if (canceled()) throw UpdateIssue.canceled;
          total += chunk.length;
          if (total > size) throw UpdateIssue.invalid;
          await output.writeFrom(chunk);
          progress(total / size);
          if (canceled()) throw UpdateIssue.canceled;
        }
      } finally {
        await output.close();
      }
      if (canceled()) throw UpdateIssue.canceled;
      await check(partial);
      if (canceled()) throw UpdateIssue.canceled;
      await partial.rename(file.path);
    } catch (_) {
      if (canceled()) throw UpdateIssue.canceled;
      rethrow;
    } finally {
      if (await partial.exists()) await partial.delete();
    }
  }

  Future<void> check(File file) async {
    if (await file.length() != size ||
        (await hashes.sha256.bind(file.openRead()).first).toString() !=
            sha256) {
      throw UpdateIssue.invalid;
    }
  }
}

class UpdateJob {
  final _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 12)
    ..userAgent = 'Vaultra/$appVersion';
  bool _canceled = false;
  bool get canceled => _canceled;
  void close() {
    _canceled = true;
    _client.close(force: true);
  }

  Future<HttpClientResponse> _get(Uri uri) async {
    for (int hop = 0; hop < 5; hop++) {
      if (canceled) throw UpdateIssue.canceled;
      if (uri.scheme != 'https' ||
          uri.port != 443 ||
          uri.userInfo.isNotEmpty ||
          !const {
            'github.com',
            'api.github.com',
            'release-assets.githubusercontent.com',
            'objects.githubusercontent.com',
          }.contains(uri.host)) {
        throw UpdateIssue.invalid;
      }
      final req = await _client.getUrl(uri);
      req.followRedirects = false;
      req.headers.set(
        HttpHeaders.acceptHeader,
        uri.host == 'api.github.com'
            ? 'application/vnd.github+json'
            : 'application/octet-stream',
      );
      final res = await req.close().timeout(const Duration(seconds: 20));
      if (res.statusCode == 200) return res;
      final location = res.headers.value(HttpHeaders.locationHeader);
      if (!res.isRedirect || location == null) throw UpdateIssue.network;
      uri = uri.resolve(location);
      await res.listen(null).cancel();
    }
    throw UpdateIssue.network;
  }

  Future<Uint8List> _bytes(Uri url, int max) async {
    final data = BytesBuilder(copy: false);
    await for (final chunk in (await _get(
      url,
    )).timeout(const Duration(seconds: 20))) {
      if (data.length + chunk.length > max) throw UpdateIssue.invalid;
      data.add(chunk);
    }
    return data.takeBytes();
  }

  Future<ReleaseInfo?> check({required bool previews}) async {
    final path = '/repos/$_repository/releases';
    final uri = previews
        ? Uri.https('api.github.com', path, {'per_page': '30'})
        : Uri.https('api.github.com', '$path/latest');
    final bytes = await _bytes(uri, 2 * 1024 * 1024);
    return ReleaseInfo.newest(
      jsonDecode(utf8.decode(bytes)),
      previews: previews,
    );
  }

  Future<VerifiedDownload> download(
    ReleaseInfo release,
    UpdateTarget target,
    void Function(double) progress,
  ) async {
    if (!release.supports(target)) throw UpdateIssue.missing;
    final pkg = await SignedPackage.verify(
      release,
      target,
      await _bytes(release.asset(_manifest), 32768),
      await _bytes(release.asset('$_manifest.sig'), 64),
    );
    final root = Platform.isAndroid
        ? await getTemporaryDirectory()
        : await getApplicationCacheDirectory();
    final dir = await Directory(p.join(root.path, 'vaultra-updates'))
        .create(recursive: true);
    final file = File(p.join(dir.path, pkg.name));
    final response = await _get(release.asset(pkg.name));
    await pkg.receive(
      response.timeout(const Duration(seconds: 30)),
      file,
      canceled: () => canceled,
      progress: progress,
    );
    return VerifiedDownload._(pkg, file);
  }
}

class VerifiedDownload {
  const VerifiedDownload._(this.pkg, this.file);
  final SignedPackage pkg;
  final File file;

  Future<InstallResult> install() async {
    await pkg.check(file);
    switch (pkg.target) {
      case UpdateTarget.android:
        final allowed = await Device.channel.invokeMethod<bool>(
          'installUpdate',
          file.path,
        );
        return allowed == true
            ? InstallResult.launched
            : InstallResult.permission;
      case UpdateTarget.portable:
        final dest = await getSaveLocation(suggestedName: pkg.name);
        if (dest == null) return InstallResult.canceled;
        final saved = await file.copy(dest.path);
        await pkg.check(saved);
        return InstallResult.saved;
      case UpdateTarget.setup:
        final dir = p.dirname(Platform.resolvedExecutable);
        await Process.start(file.path, [
          '/SILENT',
          '/SUPPRESSMSGBOXES',
          '/NORESTART',
          '/SP-',
          '/DIR=$dir',
          '/updatefrom=$pid',
        ], mode: ProcessStartMode.detached);
        await ServicesBinding.instance.exitApplication(AppExitType.required);
        return InstallResult.launched;
    }
  }
}
