part of 'external_import.dart';

Future<void> _readExport(
  _Decoded result,
  ImportSource source,
  Uint8List bytes,
  String? password,
) async {
  if (bytes.length >= 4 &&
      bytes[0] == 80 &&
      bytes[1] == 75 &&
      bytes[2] == 3 &&
      bytes[3] == 4) {
    bytes = _unzip(bytes, password);
  }
  if (source == ImportSource.stratum || source == ImportSource.andOtp) {
    final prefix = utf8
        .decode(bytes.take(64).toList(), allowMalformed: true)
        .trimLeft();
    if (!prefix.startsWith('{') &&
        !prefix.startsWith('[') &&
        !prefix.startsWith('otpauth://')) {
      bytes = await _openBinary(source, bytes, password);
    }
  }
  var text = utf8.decode(bytes).trim();
  if (text.startsWith('otpauth-migration://')) {
    _readMigration(result, text);
    return;
  }
  if (text.startsWith('{') || text.startsWith('[')) {
    final data = jsonDecode(text);
    if (data is _Json &&
        data.containsKey('encryptedData') &&
        data.containsKey('kdfParams')) {
      final clear = await _openEnte(data, password);
      try {
        text = utf8.decode(clear).trim();
        if (text.startsWith('{') || text.startsWith('[')) {
          _readJson(result, jsonDecode(text));
          return;
        }
      } finally {
        clear.fillRange(0, clear.length, 0);
      }
    } else {
      if (data is _Json &&
          data['servicesEncrypted'] is String &&
          (data['servicesEncrypted'] as String).isNotEmpty) {
        final clear = await _openTwoFas(data['servicesEncrypted'], password);
        try {
          data['services'] = jsonDecode(utf8.decode(clear)) as List;
        } finally {
          clear.fillRange(0, clear.length, 0);
        }
      }
      _readJson(result, data);
      return;
    }
  }
  if (text.isEmpty) throw ImportProblem.empty;
  final first = const LineSplitter()
      .convert(text.substring(0, text.length.clamp(0, 4096)))
      .first;
  if (!first.contains('://') && first.contains(',')) {
    _readCsv(result, text);
  } else if (text.contains('otpauth://') || text.contains('steam://')) {
    var row = 0;
    for (final line in const LineSplitter().convert(text)) {
      row++;
      if (line.trim().isEmpty) continue;
      result.read(row, () => _uri(line.trim()));
    }
  } else {
    throw ImportProblem.format;
  }
}

void _readJson(_Decoded result, dynamic data) {
  final groups = <String, String>{};
  var vault = false;
  if (data is _Json) {
    if (data['db'] is String) throw ImportProblem.plainAegis;
    if (data['encrypted'] == true || data['encryptedData'] != null) {
      throw ImportProblem.plainOnly;
    }
    if (data['db'] is _Json) data = data['db'];
    final folders = data['groups'] ?? data['folders'];
    if (folders is List) {
      for (final group in folders.whereType<_Json>()) {
        final id = group['id'] ?? group['uuid'];
        if (id != null && group['name'] is String) {
          groups['$id'] = group['name'];
        }
      }
    }
    final accounts = data['accounts'];
    if (accounts is List &&
        accounts.whereType<_Json>().any((a) => a['vaults'] is List)) {
      _readOnePassword(result, accounts);
      return;
    }
    vault =
        data['items'] is List &&
        (data.containsKey('folders') ||
            data.containsKey('encrypted') ||
            (data['items'] as List).whereType<_Json>().any(
              (i) => i.containsKey('login'),
            ));
    final list =
        data['entries'] ??
        data['services'] ??
        data['Authenticators'] ??
        data['authenticators'] ??
        accounts ??
        data['items'] ??
        data['tokens'] ??
        data['uris'] ??
        data['data'] ??
        data['otpAuthUris'] ??
        data['otpauth'] ??
        data['codes'];
    if (list is List) {
      data = list;
    } else if (data.keys.any(
      (key) => const [
        'secret',
        'uri',
        'otpauth',
        'otpAuth',
        'totp',
        'rawData',
        'Secret',
        'otpAuthUri',
        'otpauthUri',
        'otp',
        'totpKey',
        'key',
      ].contains(key),
    )) {
      data = [data];
    } else {
      throw ImportProblem.format;
    }
  }
  if (data is! List) throw ImportProblem.format;
  for (final (i, item) in data.indexed) {
    result.read(i + 1, () {
      if (item is String) return _uri(item.trim());
      if (item is! _Json) throw ImportProblem.format;
      if (vault && item['login'] == null) return null;
      return _record(item, groups);
    });
  }
}

String _value(List<dynamic> options) {
  for (final v in options) {
    if (v is String && v.trim().isNotEmpty) return v.trim();
  }
  return '';
}

_Entry? _record(_Json item, Map<String, String> groups) {
  final otp = item['otp'] is _Json ? item['otp'] as _Json : null;
  final info = (item['info'] ?? item['content'] ?? otp ?? item) as _Json;
  final login = item['login'] as _Json?;
  if (login != null && _value([login['totp']]).isEmpty) return null;
  final issuer = _value([
    item['issuer'],
    item['Issuer'],
    item['issuerName'],
    item['provider'],
    if (otp != null || login != null) item['name'],
    info['issuer'],
    item['service'],
  ]);
  var account = _value([
    login?['username'],
    info['account'],
    info['label'],
    item['account'],
    item['userName'],
    item['Username'],
    item['username'],
    item['email'],
    item['accountName'],
    item['label'],
    item['name'],
    info['name'],
    issuer,
  ]);
  if (issuer.isNotEmpty && account.startsWith('$issuer:')) {
    account = account.substring(issuer.length + 1).trim();
  }
  final display = item['display'];
  final tags =
      item['groups'] ??
      item['tags'] ??
      (display is _Json ? display['tags'] : null);
  final group = _value([
    item['group'],
    item['groupId'],
    item['folderId'],
    item['folder'],
    if (tags is List && tags.isNotEmpty) tags.first,
  ]);
  final folder = groups[group] ?? group;
  final totp = _value([login?['totp'], item['totp'], item['otp']]);
  final secret = _value([
    if (login != null) totp,
    info['secret'],
    item['secret'],
    item['Secret'],
    totp,
    item['totpKey'],
    item['key'],
  ]);
  final link = _value([
    info['uri'],
    item['rawData'],
    item['otpauth'],
    item['otpAuth'],
    item['otpAuthUri'],
    item['otpauthUri'],
    item['otpAuthURI'],
    if (secret.startsWith('otpauth://')) secret,
    if (totp.contains('://')) totp,
    if (secret.isEmpty) info['link'],
    item['url'],
  ]);
  if (link.startsWith('otpauth://') || link.startsWith('steam://')) {
    return _uri(link, account: account, issuer: issuer, folder: folder);
  }
  if (secret.isEmpty) throw link.isEmpty ? Issue.key : Issue.uri;
  final type =
      (login != null
              ? 'totp'
              : info['tokenType'] ??
                    item['type'] ??
                    item['kind'] ??
                    item['Type'] ??
                    'totp')
          .toString()
          .toLowerCase();
  final steam = type == 'steam' || type == '4';
  if (!steam && type != 'totp' && type != '2') throw Issue.unsupported;
  final algorithm =
      (info['algo'] ?? info['algorithm'] ?? item['Algorithm'] ?? 'SHA1')
          .toString()
          .toUpperCase()
          .replaceAll('-', '');
  final algo = switch (algorithm) {
    'SHA1' || '0' => steam ? Algorithm.steam : Algorithm.sha1,
    'SHA256' || '1' when !steam => Algorithm.sha256,
    'SHA512' || '2' when !steam => Algorithm.sha512,
    _ => throw Issue.parameters,
  };
  int number(dynamic value, int fallback) =>
      value == null ? fallback : int.tryParse(value.toString()) ?? 0;
  final spec = Spec(
    algo,
    number(info['digits'] ?? item['Digits'], steam ? 5 : 6),
    number(
      info['period'] ?? item['Period'] ?? item['timer'] ?? item['timeStep'],
      30,
    ),
  );
  return (otp: Enrollment(account, issuer, secret, spec), folder: folder);
}

_Entry _uri(
  String input, {
  String account = '',
  String issuer = '',
  String folder = '',
}) {
  if (!input.startsWith('otpauth://') && !input.startsWith('steam://')) {
    throw Issue.uri;
  }
  // Some Ente versions serialize the algorithm as a qualified enum name.
  final parsed = Enrollment.parse(
    input.replaceFirstMapped(
      RegExp(r'([?&]algorithm=)Algorithm\.'),
      (m) => m[1]!,
    ),
  );
  final steam = parsed.spec.algorithm == Algorithm.steam;
  return (
    otp: Enrollment(
      _value([parsed.account, account, if (steam) 'Steam']),
      _value([parsed.issuer, issuer]),
      parsed.secret,
      parsed.spec,
    ),
    folder: folder,
  );
}

void _readOnePassword(_Decoded result, List accounts) {
  for (final account in accounts) {
    for (final vault in account['vaults'] as List) {
      for (final item in vault['items'] as List) {
        if (item['trashed'] == true) continue;
        final details = item['details'] as _Json;
        final logins = details['loginFields'] as List? ?? const [];
        final username = _value([
          for (final f in logins)
            if (f['designation'] == 'username') f['value'],
        ]);
        for (final section in details['sections'] as List? ?? const []) {
          for (final field in section['fields'] as List? ?? const []) {
            final value = field['value'];
            if (value is! _Json || value['totp'] == null) continue;
            result.read(
              result.count + 1,
              () => _record({
                'issuer': item['overview']?['title'],
                'username': username,
                'totp': value['totp'],
              }, const {}),
            );
          }
        }
      }
    }
  }
}

/// RFC 4180 quoting, including embedded newlines in unrelated password fields.
Iterable<List<String>> _csvRows(String text) sync* {
  var quoted = false;
  var row = <String>[];
  final cell = StringBuffer();
  for (var i = 0; i <= text.length; i++) {
    final ch = i == text.length ? '\n' : text[i];
    if (ch == '"') {
      if (quoted && i + 1 < text.length && text[i + 1] == '"') {
        cell.write('"');
        i++;
      } else {
        quoted = !quoted;
      }
    } else if (!quoted && (ch == ',' || ch == '\n' || ch == '\r')) {
      if (row.length >= 512) throw ImportProblem.tooLarge;
      row.add(cell.toString().trim());
      cell.clear();
      if (ch != ',') {
        if (row.length > 1 || row.first.isNotEmpty) yield row;
        row = [];
        if (ch == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      }
    } else {
      cell.write(ch);
    }
  }
  if (quoted) throw ImportProblem.damaged;
}

void _readCsv(_Decoded result, String text) {
  final rows = _csvRows(text).iterator;
  if (!rows.moveNext()) throw ImportProblem.empty;
  final header = rows.current
      .map((s) => s.toLowerCase().replaceAll(RegExp('[ _-]'), ''))
      .toList();
  const keys = [
    'logintotp',
    'onetimepassword',
    'totp',
    'otp',
    'otpauth',
    'totpsecret',
    'secret',
    'uri',
  ];
  if (!header.any(keys.contains)) throw ImportProblem.format;
  var line = 1;
  while (rows.moveNext()) {
    final row = rows.current;
    result.read(++line, () {
      if (row.length != header.length) throw ImportProblem.damaged;
      String? field(List<String> options) {
        for (final option in options) {
          final i = header.indexOf(option);
          if (i >= 0 && row[i].isNotEmpty) return row[i];
        }
        return null;
      }

      final otp = field(keys);
      if (otp == null) return null;
      return _record({
        'totp': otp,
        'issuer': field(['issuer', 'title', 'name', 'service']),
        'account': field([
          'account',
          'loginusername',
          'username',
          'email',
          'label',
        ]),
        'period': field(['period']),
        'algorithm': field(['algorithm', 'algo']),
        'digits': field(['digits']),
        'folder': field(['folder']),
      }, const {});
    });
  }
}
