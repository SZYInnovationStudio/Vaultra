import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/totp.dart';
import 'database.dart';

final _random = Random.secure();
Uint8List randomBytes(int count) =>
    Uint8List.fromList(List.generate(count, (_) => _random.nextInt(256)));
String newId() =>
    randomBytes(16).map((b) => b.toRadixString(16).padLeft(2, '0')).join();

abstract interface class Safe {
  Future<String?> read(String name);
  Future<void> write(String name, String? value);
}

class DeviceSafe implements Safe {
  final _store = const FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );
  @override
  Future<String?> read(String name) => _store.read(key: name);
  @override
  Future<void> write(String name, String? value) => value == null
      ? _store.delete(key: name)
      : _store.write(key: name, value: value);
}

final _aes = AesGcm.with256bits();

Future<String> _seal(List<int> bytes, SecretKey key, String purpose) async {
  final box = await _aes.encrypt(
    bytes,
    secretKey: key,
    aad: utf8.encode(purpose),
  );
  return base64Encode(box.concatenation());
}

Future<List<int>> _open(String sealed, SecretKey key, String purpose) {
  final box = SecretBox.fromConcatenation(
    base64Decode(sealed),
    nonceLength: _aes.nonceLength,
    macLength: _aes.macAlgorithm.macLength,
  );
  return _aes.decrypt(box, secretKey: key, aad: utf8.encode(purpose));
}

const _format = 'vaultra-1/pbkdf2-sha256-600000/aes-256-gcm';
const maxBackupBytes = 16 * 1024 * 1024;

Future<SecretKey> _derive(String password, List<int> salt) async {
  final bytes = await Isolate.run(() async {
    final kdf = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: 600000,
      bits: 256,
    );
    final key = await kdf.deriveKey(
      secretKey: SecretKey(utf8.encode(password)),
      nonce: salt,
    );
    return key.extractBytes();
  });
  return SecretKey(bytes);
}

/// Plaintext keys stay within the input and cryptographic boundaries.
class SecretService {
  SecretService._(this._installationKey, this.newInstallation);
  final bool newInstallation;
  final SecretKey _installationKey;

  static Future<SecretService> connect(Safe safe, {required bool empty}) async {
    var data = await safe.read('installation.v1');
    final created = data == null;
    if (data == null) {
      if (!empty) throw Issue.storage;
      data = base64Encode(randomBytes(32));
      await safe.write('installation.v1', data);
      if (await safe.read('installation.v1') != data) throw Issue.storage;
    }
    return SecretService._(SecretKey(base64Decode(data)), created);
  }

  Future<String> protect(String id, String input) =>
      _seal(decodeKey(input), _installationKey, id);

  Future<List<int>> _secret(Account item) =>
      _open(item.sealedKey, _installationKey, item.id);

  /// Transient comparison only. Labels and random IDs vary between exports.
  Future<String> tokenIdentity(Account item) async {
    final bytes = await _secret(item);
    try {
      final digest = await Sha256().hash(bytes);
      return [
        item.algorithm,
        item.digits,
        item.period,
        base64Encode(digest.bytes),
      ].join('/');
    } finally {
      bytes.fillRange(0, bytes.length, 0);
    }
  }

  Future<String> code(Account item, int seconds) async =>
      item.spec.generate(await _secret(item), seconds);

  Future<Uint8List> export(List<Account> accounts, String password) async {
    if (password.length < 10) throw Issue.weak;
    final salt = randomBytes(16);
    final key = await _derive(password, salt);
    final records = <Map<String, dynamic>>[];
    for (final item in accounts) {
      records.add(
        item.toJson()
          ..remove('sealedKey')
          ..['key'] = base64Encode(await _secret(item)),
      );
    }
    final box = await _seal(utf8.encode(jsonEncode(records)), key, _format);
    final file = utf8.encode(
      jsonEncode({'format': _format, 'salt': base64Encode(salt), 'data': box}),
    );
    if (file.length > maxBackupBytes) throw Issue.file;
    return file;
  }

  Future<List<Account>> import(Uint8List file, String password) async {
    try {
      if (file.length > maxBackupBytes) throw Issue.damaged;
      final bundle = jsonDecode(utf8.decode(file)) as Map;
      if (bundle['format'] != _format || bundle.length != 3) {
        throw Issue.damaged;
      }
      final salt = base64Decode(bundle['salt'] as String);
      final data = bundle['data'] as String;
      if (salt.length != 16 || data.length < 40) throw Issue.damaged;
      final plain = await _open(data, await _derive(password, salt), _format);
      final records = jsonDecode(utf8.decode(plain)) as List;
      final ids = <String>{};
      final items = <Account>[];
      for (final record in records.cast<Map<String, dynamic>>()) {
        final id = record['id'] as String;
        final key = base64Decode(record.remove('key') as String);
        if (!ids.add(id) || key.length < 10 || key.length > 640) {
          throw Issue.damaged;
        }
        record['sealedKey'] = await _seal(key, _installationKey, id);
        items.add(Account.fromJson(record)..validate());
      }
      return items;
    } on SecretBoxAuthenticationError {
      // Authentication failure cannot distinguish a wrong key from modified data.
      throw Issue.password;
    } catch (_) {
      throw Issue.damaged;
    }
  }
}
