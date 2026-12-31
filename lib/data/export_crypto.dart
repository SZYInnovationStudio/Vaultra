part of 'external_import.dart';

String _password(String? input) {
  if (input == null || input.isEmpty) throw ImportProblem.passwordRequired;
  return input;
}

Future<Uint8List> _openEnte(_Json data, String? password) async {
  if ((data['version'] ?? 1) != 1) throw ImportProblem.format;
  final params = data['kdfParams'] as _Json;
  final salt = base64Decode(params['salt']);
  final header = base64Decode(data['encryptionNonce']);
  final cipher = base64Decode(data['encryptedData']);
  final mem = params['memLimit'] as int, ops = params['opsLimit'] as int;
  if (salt.length != 16 ||
      header.length != 24 ||
      cipher.length <= 17 ||
      ops < 1 ||
      mem < 8192) {
    throw ImportProblem.damaged;
  }
  // Do not let an untrusted header request arbitrary native allocations.
  if (mem > 1 << 30 || ops > 10 || mem * ops > 4 << 30) {
    throw ImportProblem.resources;
  }
  final raw = utf8.encode(_password(password));
  sodium.SecureKey? key;
  try {
    final crypto = (await sodium.SodiumSumoInit.init()).crypto;
    try {
      key = crypto.pwhash.callRaw(
        outLen: 32,
        password: Int8List.sublistView(raw),
        salt: salt,
        opsLimit: ops,
        memLimit: mem,
        alg: sodium.CryptoPwhashAlgorithm.argon2id13,
      );
    } catch (_) {
      throw ImportProblem.resources;
    }
    // Ente exports a single authenticated frame. Older versions use
    // TAG_MESSAGE instead of TAG_FINAL for that frame.
    final frame =
        await Stream.fromIterable([
              sodium.SecretStreamCipherMessage(header),
              sodium.SecretStreamCipherMessage(cipher),
            ])
            .transform(
              crypto.secretStream.createPullEx(key, requireFinalized: false),
            )
            .single;
    if (frame.tag != sodium.SecretStreamMessageTag.finalPush &&
        frame.tag != sodium.SecretStreamMessageTag.message) {
      throw ImportProblem.damaged;
    }
    return frame.message;
  } on ImportProblem {
    rethrow;
  } catch (_) {
    throw ImportProblem.password;
  } finally {
    key?.dispose();
    raw.fillRange(0, raw.length, 0);
  }
}

Future<Uint8List> _aes(
  Uint8List data,
  Uint8List iv,
  Uint8List salt,
  String? password,
  KdfAlgorithm kdf,
) async {
  if (iv.length < 8 ||
      iv.length > 32 ||
      salt.isEmpty ||
      salt.length > 1024 ||
      data.length <= 16) {
    throw ImportProblem.damaged;
  }
  final raw = utf8.encode(_password(password));
  final input = SecretKey(raw);
  SecretKey? key;
  try {
    key = await kdf.deriveKey(secretKey: input, nonce: salt);
    final clear = await AesGcm.with256bits(nonceLength: iv.length).decrypt(
      SecretBox(
        data.sublist(0, data.length - 16),
        nonce: iv,
        mac: Mac(data.sublist(data.length - 16)),
      ),
      secretKey: key,
    );
    return Uint8List.fromList(clear);
  } on SecretBoxAuthenticationError {
    throw ImportProblem.password;
  } finally {
    raw.fillRange(0, raw.length, 0);
    input.destroy();
    key?.destroy();
  }
}

Future<Uint8List> _openTwoFas(String data, String? password) {
  final parts = data.split(':');
  if (parts.length != 3) throw ImportProblem.damaged;
  return _aes(
    base64Decode(parts.first),
    base64Decode(parts.last),
    base64Decode(parts[1]),
    password,
    Pbkdf2(macAlgorithm: Hmac.sha256(), iterations: 10000, bits: 256),
  );
}

// Older Authenticator Pro exports predate the authenticated Stratum format.
// Accept only the exact header and a well-formed Authenticator Pro document.
Future<Uint8List> _legacyStratum(Uint8List data, String? password) async {
  if (data.length < 68 || (data.length - 52) % 16 != 0) {
    throw ImportProblem.damaged;
  }
  final raw = utf8.encode(_password(password));
  final input = SecretKey(raw);
  SecretKey? key;
  try {
    key = await Pbkdf2(
      macAlgorithm: Hmac.sha1(),
      iterations: 64000,
      bits: 256,
    ).deriveKey(secretKey: input, nonce: data.sublist(16, 36));
    final clear = await AesCbc.with256bits(macAlgorithm: MacAlgorithm.empty)
        .decrypt(
          SecretBox(
            data.sublist(52),
            nonce: data.sublist(36, 52),
            mac: Mac.empty,
          ),
          secretKey: key,
        );
    final doc = jsonDecode(utf8.decode(clear));
    if (doc is! _Json || doc['Authenticators'] is! List) {
      throw ImportProblem.password;
    }
    return Uint8List.fromList(clear);
  } catch (_) {
    throw ImportProblem.password;
  } finally {
    raw.fillRange(0, raw.length, 0);
    input.destroy();
    key?.destroy();
  }
}

// andOTP originally stored a nonce followed by a single authenticated box.
Future<Uint8List> _legacyAndOtp(Uint8List data, String? password) async {
  final raw = utf8.encode(_password(password));
  final key = SecretKey((await Sha256().hash(raw)).bytes);
  try {
    final clear = await AesGcm.with256bits().decrypt(
      SecretBox.fromConcatenation(data, nonceLength: 12, macLength: 16),
      secretKey: key,
    );
    return Uint8List.fromList(clear);
  } on SecretBoxAuthenticationError {
    throw ImportProblem.password;
  } finally {
    raw.fillRange(0, raw.length, 0);
    key.destroy();
  }
}

Future<Uint8List> _openBinary(
  ImportSource source,
  Uint8List data,
  String? password,
) async {
  if (source == ImportSource.stratum) {
    if (data.length <= 60) throw ImportProblem.damaged;
    final header = ascii.decode(data.sublist(0, 16), allowInvalid: true);
    if (header == 'AuthenticatorPro') return _legacyStratum(data, password);
    if (header != 'AUTHENTICATORPRO') {
      throw ImportProblem.plainOnly;
    }
    return _aes(
      data.sublist(44),
      data.sublist(32, 44),
      data.sublist(16, 32),
      password,
      Argon2id(parallelism: 4, memory: 65536, iterations: 3, hashLength: 32),
    );
  }
  if (source == ImportSource.andOtp) {
    if (data.length <= 44) throw ImportProblem.damaged;
    final rounds = ByteData.sublistView(data).getUint32(0);
    if (ascii.decode(data.sublist(0, 10), allowInvalid: true) == '-----BEGIN' ||
        data.every((b) => b < 128)) {
      throw ImportProblem.plainOnly;
    }
    // Both versions use authenticated AES-GCM, with no identifying magic.
    // The old nonce can begin with what looks like a valid iteration count.
    if (rounds > 0 && rounds <= 1000000) {
      try {
        return await _aes(
          data.sublist(28),
          data.sublist(16, 28),
          data.sublist(4, 16),
          password,
          Pbkdf2(macAlgorithm: Hmac.sha1(), iterations: rounds, bits: 256),
        );
      } on ImportProblem catch (error) {
        if (error != ImportProblem.password) rethrow;
      }
    }
    return _legacyAndOtp(data, password);
  }
  throw ImportProblem.format;
}

/// Only decode the data document. Ignore paths, links, images and attachments.
/// Check output as well as the untrusted size declared by the ZIP directory.
class _BoundedOutput extends OutputMemoryStream {
  void _check(int count) {
    if (count < 0 || length + count > maxBackupBytes) {
      throw ImportProblem.tooLarge;
    }
  }

  @override
  void reserve(int total) {
    if (total > maxBackupBytes) throw ImportProblem.tooLarge;
    super.reserve(total);
  }

  @override
  void writeByte(int value) {
    _check(1);
    super.writeByte(value);
  }

  @override
  void writeBytes(List<int> bytes, {int? length}) {
    _check(length ?? bytes.length);
    super.writeBytes(bytes, length: length);
  }

  @override
  void writeStream(InputStream stream) {
    _check(stream.length);
    super.writeStream(stream);
  }

  @override
  void writeBackReference(int distance, int count) {
    _check(count);
    super.writeBackReference(distance, count);
  }
}

Uint8List _unzip(Uint8List bytes, String? password) {
  try {
    final archive = ZipDecoder().decodeBytes(
      bytes,
      verify: true,
      password: password,
    );
    final files = archive.files.where(
      (f) => f.isFile && !f.isSymbolicLink && !f.name.startsWith('__MACOSX/'),
    );
    String name(ArchiveFile f) => f.name.split('/').last.toLowerCase();
    final primary = files.where(
      (f) => const ['export.data', 'raivo-otp-export.json'].contains(name(f)),
    );
    final candidates = primary.isNotEmpty
        ? primary
        : files.where(
            (f) =>
                const ['.json', '.txt', '.2fas', '.csv'].any(name(f).endsWith),
          );
    if (candidates.length != 1) throw ImportProblem.format;
    final file = candidates.single;
    if (file.size > maxBackupBytes) throw ImportProblem.tooLarge;
    final output = _BoundedOutput();
    file.writeContent(output);
    if (file.size != output.length) throw ImportProblem.damaged;
    return output.getBytes();
  } on ArchivePasswordException {
    throw password == null
        ? ImportProblem.passwordRequired
        : ImportProblem.password;
  } on ArchiveMacException {
    throw ImportProblem.password;
  } on ArchiveLimitException {
    throw ImportProblem.tooLarge;
  } on ArchiveUnsupportedException {
    throw ImportProblem.plainOnly;
  }
}
