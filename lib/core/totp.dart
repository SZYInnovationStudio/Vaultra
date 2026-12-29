import 'dart:typed_data';

import 'package:crypto/crypto.dart';

enum Algorithm { sha1, sha256, sha512, steam }

enum Issue {
  key,
  uri,
  unsupported,
  account,
  parameters,
  damaged,
  password,
  storage,
  file,
  camera,
  qr,
  auth,
  wait,
  mismatch,
  weak,
  bio,
  wallpaper,
  duplicate,
  failed,
}

const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
const steamAlphabet = '23456789BCDFGHJKMNPQRTVWXY';

/// Accept grouped/padded Base32 but never silently discard a bad character.
Uint8List decodeKey(String input) {
  final raw = input.replaceAll(RegExp(r'[\s-]'), '');
  if (raw.length > 1024 || !RegExp(r'^[a-zA-Z2-7]+=*$').hasMatch(raw)) {
    throw Issue.key;
  }
  final key = raw.replaceFirst(RegExp(r'=+$'), '').toUpperCase();
  if (key.length < 16 ||
      !{0, 2, 4, 5, 7}.contains(key.length % 8) ||
      (key.length != raw.length && raw.length != (key.length + 7) ~/ 8 * 8)) {
    throw Issue.key;
  }
  var bits = 0, buffer = 0;
  final bytes = BytesBuilder();
  for (final char in key.split('')) {
    buffer = (buffer << 5) | alphabet.indexOf(char);
    bits += 5;
    if (bits >= 8) {
      bits -= 8;
      bytes.addByte(buffer >> bits);
      buffer &= (1 << bits) - 1;
    }
  }
  if (buffer != 0) throw Issue.key;
  return bytes.takeBytes();
}

class Spec {
  const Spec(this.algorithm, this.digits, this.period);
  final Algorithm algorithm;
  final int digits, period;

  void validate() {
    if (algorithm == Algorithm.steam) {
      if (digits != 5 || period != 30) throw Issue.parameters;
    } else if (![6, 8].contains(digits) || period < 1 || period > 86400) {
      throw Issue.parameters;
    }
  }

  String generate(List<int> key, int seconds) {
    validate();
    final counter = ByteData(8)..setUint64(0, seconds ~/ period);
    final hash = switch (algorithm) {
      Algorithm.sha256 => sha256,
      Algorithm.sha512 => sha512,
      _ => sha1,
    };
    final mac = Hmac(hash, key).convert(counter.buffer.asUint8List()).bytes;
    final offset = mac.last & 15;
    var value =
        ByteData.sublistView(Uint8List.fromList(mac)).getUint32(offset) &
        0x7fffffff;
    if (algorithm == Algorithm.steam) {
      final output = StringBuffer();
      for (var i = 0; i < 5; i++) {
        output.write(steamAlphabet[value % steamAlphabet.length]);
        value ~/= steamAlphabet.length;
      }
      return output.toString();
    }
    return (value % (digits == 6 ? 1000000 : 100000000)).toString().padLeft(
      digits,
      '0',
    );
  }
}

/// Only used in the enrollment form. Never passed to Riverpod or persistence.
class Enrollment {
  const Enrollment(this.account, this.issuer, this.secret, this.spec);
  final String account, issuer, secret;
  final Spec spec;
  static Enrollment parse(String input) {
    try {
      if (input.length > 8192) throw Issue.uri;
      final uri = Uri.parse(input.trim());
      if (uri.scheme == 'steam') {
        final key = uri.host.isEmpty ? uri.path : uri.host;
        decodeKey(key);
        return Enrollment('', '', key, const Spec(Algorithm.steam, 5, 30));
      }
      if (uri.scheme != 'otpauth' || uri.host != 'totp') {
        throw Issue.unsupported;
      }
      if (uri.userInfo.isNotEmpty ||
          uri.hasPort ||
          uri.hasFragment ||
          uri.queryParametersAll.values.any((values) => values.length != 1)) {
        throw Issue.uri;
      }
      final q = uri.queryParameters;
      final label = uri.pathSegments.join('/').trim();
      final colon = label.indexOf(':');
      final prefix = colon < 0 ? '' : label.substring(0, colon).trim();
      final account = label.substring(colon + 1).trim();
      final issuer = q['issuer']?.trim() ?? prefix;
      if (account.isEmpty) throw Issue.account;
      if (prefix.isNotEmpty && issuer.isNotEmpty && issuer != prefix) {
        throw Issue.uri;
      }
      final key = q['secret'] ?? '';
      decodeKey(key);
      final algo = switch ((q['algorithm'] ?? 'SHA1').toUpperCase().replaceAll(
        '-',
        '',
      )) {
        'SHA1' => Algorithm.sha1,
        'SHA256' => Algorithm.sha256,
        'SHA512' => Algorithm.sha512,
        _ => throw Issue.parameters,
      };
      final steam =
          q['encoder']?.toLowerCase() == 'steam' ||
          (issuer.toLowerCase() == 'steam' && q['digits'] == '5');
      if (steam && algo != Algorithm.sha1) throw Issue.parameters;
      final spec = Spec(
        steam ? Algorithm.steam : algo,
        int.tryParse(q['digits'] ?? (steam ? '5' : '6')) ?? 0,
        int.tryParse(q['period'] ?? '30') ?? 0,
      )..validate();
      return Enrollment(account, issuer, key, spec);
    } on FormatException {
      throw Issue.uri;
    }
  }
}
