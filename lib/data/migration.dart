part of 'external_import.dart';

/// Bounded protobuf reader for Google's MigrationPayload and OtpParameters.
/// Unknown fields are skipped according to their wire types.
Iterable<(int, Object)> _fields(Uint8List bytes) sync* {
  var cursor = 0;
  int varint() {
    var value = 0;
    for (var shift = 0; shift < 64 && cursor < bytes.length; shift += 7) {
      final b = bytes[cursor++];
      if (shift == 63 && b > 1) throw ImportProblem.damaged;
      value |= (b & 127) << shift;
      if (b < 128) return value;
    }
    throw ImportProblem.damaged;
  }

  while (cursor < bytes.length) {
    final tag = varint(), field = tag >> 3;
    if (field < 1 || field > 0x1fffffff) throw ImportProblem.damaged;
    switch (tag & 7) {
      case 0:
        yield (field, varint());
      case 1:
        cursor += 8;
      case 2:
        final length = varint();
        if (length < 0 || length > bytes.length - cursor) {
          throw ImportProblem.damaged;
        }
        final start = cursor;
        cursor += length;
        yield (field, Uint8List.sublistView(bytes, start, cursor));
      case 5:
        cursor += 4;
      default:
        throw ImportProblem.damaged;
    }
    if (cursor > bytes.length) throw ImportProblem.damaged;
  }
}

String _base32(Uint8List key) {
  if (key.length < 10 || key.length > 640) throw Issue.key;
  final out = StringBuffer();
  var bits = 0, buffer = 0;
  for (final byte in key) {
    buffer = (buffer << 8) | byte;
    bits += 8;
    while (bits >= 5) {
      bits -= 5;
      out.write(alphabet[(buffer >> bits) & 31]);
    }
  }
  if (bits > 0) out.write(alphabet[(buffer << (5 - bits)) & 31]);
  return out.toString();
}

_Entry _googleEntry(Uint8List data) {
  final fields = {for (final (field, value) in _fields(data)) field: value};
  String label(int i) =>
      fields[i] == null ? '' : utf8.decode(fields[i] as Uint8List).trim();
  if (fields[6] != 2) throw Issue.unsupported;
  final algo = switch (fields[4]) {
    null || 0 || 1 => Algorithm.sha1,
    2 => Algorithm.sha256,
    3 => Algorithm.sha512,
    _ => throw Issue.parameters,
  };
  final digits = switch (fields[5]) {
    null || 0 || 1 => 6,
    2 => 8,
    _ => throw Issue.parameters,
  };
  final issuer = label(3), name = label(2);
  final account = issuer.isNotEmpty && name.startsWith('$issuer:')
      ? name.substring(issuer.length + 1).trim()
      : name;
  return (
    otp: Enrollment(
      account.isEmpty ? issuer : account,
      issuer,
      _base32(fields[1] as Uint8List),
      Spec(algo, digits, 30),
    ),
    folder: '',
  );
}

void _readMigration(_Decoded result, String text) {
  if (text.length > 65536) throw ImportProblem.tooLarge;
  final uri = Uri.parse(text);
  if (uri.host != 'offline' || uri.queryParametersAll['data']?.length != 1) {
    throw ImportProblem.format;
  }
  final data = base64Decode(uri.queryParameters['data']!.replaceAll(' ', '+'));
  final metadata = <int, int>{};
  for (final (field, value) in _fields(data)) {
    if (field == 1) {
      result.read(result.count + 1, () => _googleEntry(value as Uint8List));
    } else if (field >= 2 && field <= 5) {
      metadata[field] = value as int;
    }
  }
  if ((metadata[2] ?? 1) != 1) throw ImportProblem.format;
  final size = metadata[3] ?? 1, index = metadata[4] ?? 0;
  if (size < 1 ||
      size > 512 ||
      index < 0 ||
      index >= size ||
      result.count == 0 ||
      (size > 1 && metadata[5] == null)) {
    throw ImportProblem.damaged;
  }
  result.batch = (id: metadata[5] ?? 0, index: index, size: size);
}
