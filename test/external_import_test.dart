import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaultra/data/device.dart';
import 'package:image/image.dart' as img;
import 'package:zxing2/qrcode.dart';
import 'package:vaultra/data/external_import.dart';
import 'package:vaultra/data/secret_service.dart';

import 'core_test.dart' show FakeSafe, key;
import 'export_samples.dart' as samples;

void main() {
  late SecretService service;
  setUp(() async {
    service = await SecretService.connect(FakeSafe(), empty: true);
  });

  for (final (source, sample) in [
    (ImportSource.ente, samples.enteFinal),
    (ImportSource.ente, samples.enteLegacy),
    (ImportSource.twoFas, samples.twoFas),
    (ImportSource.raivo, samples.raivo),
    (ImportSource.andOtp, samples.andOtp),
    (ImportSource.stratum, samples.stratum),
    (ImportSource.stratum, samples.legacyStratum),
    (ImportSource.andOtp, samples.legacyAndOtp),
  ]) {
    test(
      'independent encrypted ${source.name} export ${sample.length}',
      () async {
        Future<ImportPage> read([String? password]) => ImportPage.read(
          service,
          source,
          base64Decode(sample),
          password: password,
        );
        await expectLater(read(), throwsA(ImportProblem.passwordRequired));
        if (source != ImportSource.stratum) {
          await expectLater(read('wrong'), throwsA(ImportProblem.password));
        }
        final page = await read('demo 导入');
        expect(page.failures, isEmpty);
        final account = page.accounts.single;
        expect(account.account, 'alice');
        expect(account.issuer, 'Test');
        expect(account.sealedKey, isNot(contains(key)));
        expect(await service.code(account, 59), '287082');
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  }

  Future<ImportPage> parse(
    Object data, [
    ImportSource source = ImportSource.generic,
  ]) => ImportPage.read(
    service,
    source,
    utf8.encode(data is String ? data : jsonEncode(data)),
  );
  const uri = 'otpauth://totp/Test:alice?secret=$key&issuer=Test';
  test('all plaintext exports recover only authenticator fields', () async {
    for (final (source, data) in <(ImportSource, Object)>[
      (
        ImportSource.aegis,
        {
          'db': {
            'groups': [
              {'uuid': 'work', 'name': 'Work'},
            ],
            'entries': [
              {
                'type': 'totp',
                'name': 'alice',
                'issuer': 'Test',
                'group': 'work',
                'info': {
                  'algo': 'SHA1',
                  'period': 30,
                  'digits': 6,
                  'secret': key,
                },
              },
            ],
          },
        },
      ),
      (
        ImportSource.lastPass,
        {
          'accounts': [
            {
              'issuerName': 'Test',
              'userName': 'alice',
              'secret': key,
              'algorithm': 'SHA1',
              'timeStep': 30,
            },
          ],
        },
      ),
      (
        ImportSource.proton,
        {
          'version': 1,
          'entries': [
            {
              'content': {'entry_type': 'Totp', 'uri': uri},
            },
          ],
        },
      ),
      (
        ImportSource.bitwarden,
        {
          'encrypted': false,
          'items': [
            {
              'name': 'Unrelated',
              'login': {'password': key},
              'type': 1,
            },
            {
              'type': 1,
              'name': 'Test',
              'login': {'totp': key, 'username': 'alice'},
            },
          ],
        },
      ),
      (
        ImportSource.onePassword,
        'Title,Username,Password,One-time password\r\n"Test, Inc",alice,"a""b\nc",$uri\r\nOther,bob,test,',
      ),
      (
        ImportSource.onePassword,
        {
          'accounts': [
            {
              'vaults': [
                {
                  'items': [
                    {
                      'overview': {'title': 'Test'},
                      'details': {
                        'sections': [
                          {
                            'fields': [
                              {
                                'value': {'totp': uri},
                              },
                              {
                                'value': {'password': 'ignored'},
                              },
                            ],
                          },
                        ],
                      },
                    },
                  ],
                },
              ],
            },
          ],
        },
      ),
      (
        ImportSource.ente,
        {
          'items': [
            {
              'rawData': uri,
              'display': {
                'tags': ['Work'],
              },
            },
          ],
        },
      ),
      (
        ImportSource.twoFas,
        {
          'schemaVersion': 4,
          'services': [
            {
              'name': 'Test',
              'secret': key,
              'otp': {'tokenType': 'TOTP', 'account': 'alice', 'digits': 6},
            },
          ],
        },
      ),
      (
        ImportSource.stratum,
        {
          'Authenticators': [
            {
              'Username': 'alice',
              'Issuer': 'Test',
              'Type': 2,
              'Algorithm': 0,
              'Secret': key,
              'Digits': 6,
              'Period': 30,
            },
          ],
        },
      ),
      (
        ImportSource.andOtp,
        [
          {'type': 'TOTP', 'secret': key, 'label': 'alice', 'issuer': 'Test'},
        ],
      ),
      (
        ImportSource.raivo,
        [
          {
            'kind': 'TOTP',
            'timer': '30',
            'digits': '6',
            'issuer': 'Test',
            'account': 'alice',
            'secret': key,
          },
        ],
      ),
      (ImportSource.generic, [uri]),
      (ImportSource.generic, uri),
    ]) {
      final page = await parse(data, source);
      expect(page.failures, isEmpty, reason: source.name);
      final item = page.accounts.single;
      expect(item.account, 'alice');
      expect(item.issuer, 'Test');
      expect(await service.code(item, 59), '287082');
      if (source == ImportSource.aegis || source == ImportSource.ente) {
        expect(item.folder, 'Work');
      }
    }
  });

  test('row numbers, no silent parameter changes, no secret in errors', () async {
    final page = await parse(
      '$uri\n\nnot an OTP\notpauth://hotp/Test?secret=$key\n$uri&digits=4\n$uri&algorithm=SHA512&period=60&digits=8',
    );
    expect(page.accounts.length, 2);
    expect(page.accounts.last.algorithm, 'sha512');
    expect(page.accounts.last.period, 60);
    expect(page.accounts.last.digits, 8);
    expect(page.failures, [
      (row: 3, problem: ImportProblem.uri),
      (row: 4, problem: ImportProblem.unsupported),
      (row: 5, problem: ImportProblem.parameters),
    ]);
    expect(page.failures.toString(), isNot(contains(key)));
    final bad = await parse([
      {'account': 'bad', 'secret': 'XX'},
      uri,
      42,
    ]);
    expect(bad.failures.map((f) => f.row), [1, 3]);
    expect(bad.accounts.length, 1);
    await expectLater(
      parse('{"db":"encrypted"}'),
      throwsA(ImportProblem.plainAegis),
    );
    await expectLater(
      parse({'encrypted': true}),
      throwsA(ImportProblem.plainOnly),
    );
    await expectLater(
      parse('{"secret":"$key"'),
      throwsA(ImportProblem.damaged),
    );
    await expectLater(parse([]), throwsA(ImportProblem.empty));
    await expectLater(
      parse('otpauth-migration://offline?data=Cv8='),
      throwsA(ImportProblem.damaged),
    );
    final expensive = jsonDecode(utf8.decode(base64Decode(samples.enteFinal)));
    expensive['kdfParams']['memLimit'] = 1 << 40;
    await expectLater(parse(expensive), throwsA(ImportProblem.resources));
  });

  test(
    'merge compares key bytes and parameters, replace retains unique imports',
    () async {
      final current = (await parse(uri)).accounts;
      final page = await parse([
        uri,
        uri.replaceFirst('alice', 'bob').replaceFirst(key, key.toLowerCase()),
        '$uri&digits=8',
      ]);
      final plan = await (ImportBatch()..add(page)).preview(service, current);
      expect(plan.skipped(false), 2);
      expect(plan.selected(false).single.digits, 8);
      expect(plan.skipped(true), 1);
      expect(plan.selected(true).length, 2);
    },
  );

  test('Google migration QR image, multi-token payload and ordered batch', () async {
    List<int> token(String user, {int type = 2, int algo = 1, int digits = 1}) {
      final label = utf8.encode('Test:$user');
      final item = [
        10,
        20,
        ...ascii.encode('12345678901234567890'),
        18,
        label.length,
        ...label,
        26,
        4,
        ...ascii.encode('Test'),
        32,
        algo,
        40,
        digits,
        48,
        type,
      ];
      return [10, item.length, ...item];
    }

    String migration(int index, {int id = 17}) {
      final data = base64Encode([
        if (index == 0) ...[
          ...token('alice'),
          ...token('bob', algo: 2, digits: 2),
        ] else ...[
          ...token('carol', algo: 3),
          ...token('counter', type: 1),
        ],
        16,
        1,
        24,
        2,
        32,
        index,
        40,
        id,
      ]);
      return 'otpauth-migration://offline?data=${Uri.encodeQueryComponent(data)}';
    }

    final uri = migration(0);
    final matrix = Encoder.encode(uri, ErrorCorrectionLevel.m).matrix!;
    final image = img.Image(
      width: (matrix.width + 8) * 5,
      height: (matrix.height + 8) * 5,
    );
    img.fill(image, color: img.ColorRgb8(255, 255, 255));
    for (int y = 0; y < matrix.height; y++) {
      for (int x = 0; x < matrix.width; x++) {
        if (matrix.get(x, y) == 1) {
          final left = (x + 4) * 5, top = (y + 4) * 5;
          img.fillRect(
            image,
            x1: left,
            y1: top,
            x2: left + 4,
            y2: top + 4,
            color: img.ColorRgb8(0, 0, 0),
          );
        }
      }
    }

    final first = await parse(
      await Device.scan(img.encodePng(image)),
      ImportSource.google,
    );
    final second = await parse(migration(1), ImportSource.google);
    final other = await parse(migration(1, id: 18), ImportSource.google);
    final batch = ImportBatch()..add(second);
    expect(batch.complete, isFalse);
    expect(() => batch.add(other), throwsA(ImportProblem.differentBatch));
    expect(() => batch.add(second), throwsA(ImportProblem.repeatedPage));
    batch.add(first);
    expect(batch.complete, isTrue);
    final preview = await batch.preview(service, []);
    expect(preview.unique.map((a) => a.account), ['alice', 'bob', 'carol']);
    expect(preview.unique.map((a) => a.algorithm), [
      'sha1',
      'sha256',
      'sha512',
    ]);
    expect(preview.unique[1].digits, 8);
    expect(await service.code(preview.unique.first, 59), '287082');
    expect(preview.failures.single, (
      row: 4,
      problem: ImportProblem.unsupported,
    ));
  });
}
