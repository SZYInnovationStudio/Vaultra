import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:vaultra/core/totp.dart';
import 'package:vaultra/data/database.dart';
import 'package:vaultra/data/secret_service.dart';

class FakeSafe implements Safe {
  final map = <String, String?>{};
  @override
  Future<String?> read(String name) async => map[name];
  @override
  Future<void> write(String name, String? value) async {
    map[name] = value;
  }
}

const key = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';
Future<Account> fixture(SecretService service) async {
  final id = newId();
  return Account(
    id: id,
    account: 'test@example.com',
    issuer: 'Microsoft',
    folder: 'work',
    algorithm: 'sha1',
    digits: 6,
    period: 30,
    favorite: true,
    pinned: true,
    uses: 1,
    sealedKey: await service.protect(id, key),
  );
}

void main() {
  test('RFC 6238 Appendix B, all 18 vectors', () {
    for (final (time, a, b, c) in [
      (59, '94287082', '46119246', '90693936'),
      (1111111109, '07081804', '68084774', '25091201'),
      (1111111111, '14050471', '67062674', '99943326'),
      (1234567890, '89005924', '91819424', '93441116'),
      (2000000000, '69279037', '90698825', '38618901'),
      (20000000000, '65353130', '77737706', '47863826'),
    ]) {
      for (final (algo, len, expected) in [
        (Algorithm.sha1, 20, a),
        (Algorithm.sha256, 32, b),
        (Algorithm.sha512, 64, c),
      ]) {
        expect(
          Spec(
            algo,
            8,
            30,
          ).generate(('1234567890' * 7).substring(0, len).codeUnits, time),
          expected,
        );
      }
    }
  });
  test('Microsoft personal third-party enrollment, grouped Base32, custom period', () {
    final item = Enrollment.parse(
      'otpauth://totp/Microsoft:user%40example.com?secret=$key&issuer=Microsoft',
    );
    expect(item.account, 'user@example.com');
    expect(item.spec.generate(decodeKey(item.secret), 59), '287082');
    expect(
      const Spec(
        Algorithm.sha1,
        6,
        60,
      ).generate(decodeKey(key.toLowerCase()), 119),
      '287082',
    );
    expect(
      Enrollment.parse('steam://$key').spec.generate(decodeKey(key), 59),
      hasLength(5),
    );
    expect(
      () => Enrollment.parse('otpauth://hotp/a?secret=$key'),
      throwsA(Issue.unsupported),
    );
    expect(
      () => Enrollment.parse('otpauth://totp/a?secret=$key&period=0'),
      throwsA(Issue.parameters),
    );
    expect(
      () => Enrollment.parse('otpauth://totp/a?secret=$key&secret=$key'),
      throwsA(Issue.uri),
    );
    for (final bad in [
      '',
      'INVALID01',
      'ZZZZZZZZZZZZZZZZZ',
      '1234567890123456789',
    ]) {
      expect(() => decodeKey(bad), throwsA(Issue.key));
    }
  });
  test(
    'Authenticated cross-install restore, bad password and tampering',
    () async {
      final a = await SecretService.connect(FakeSafe(), empty: true);
      final b = await SecretService.connect(FakeSafe(), empty: true);
      final entry = await fixture(a);
      const password = 'test only : long passphrase';
      final data = await a.export([entry], password);
      expect(utf8.decode(data), isNot(contains('Microsoft')));
      expect(utf8.decode(data), isNot(contains(key)));
      final result = (await b.import(data, password)).single;
      expect(result.sealedKey, isNot(entry.sealedKey));
      expect(await b.code(result, 59), '287082');
      await expectLater(
        b.import(data, 'wrong-password'),
        throwsA(Issue.password),
      );
      final body = jsonDecode(utf8.decode(data)) as Map;
      final bytes = base64Decode(body['data'])..[18] ^= 1;
      body['data'] = base64Encode(bytes);
      await expectLater(
        b.import(utf8.encode(jsonEncode(body)), password),
        throwsA(Issue.password),
      );
      await expectLater(
        b.import(Uint8List(10), password),
        throwsA(Issue.damaged),
      );
    },
    timeout: const Timeout(Duration(minutes: 4)),
  );
  test('Drift merge, replace, rollback, ciphertext only', () async {
    final db = VaultDb(NativeDatabase.memory());
    addTearDown(db.close);
    final service = await SecretService.connect(FakeSafe(), empty: true);
    final first = await fixture(service), second = await fixture(service);
    await db.save(first);
    final raw =
        (await db.customSelect('SELECT * FROM accounts').getSingle()).data;
    expect(raw.toString(), isNot(contains(key)));
    await db.restore([
      first.copyWith(account: 'other'),
      second,
    ], replace: false);
    expect(await db.load(), containsAll([first, second]));
    await expectLater(
      db.restore([first, second.copyWith(account: '')], replace: true),
      throwsA(Issue.account),
    );
    expect(await db.load(), hasLength(2));
    await db.restore([second], replace: true);
    expect(await db.load(), [second]);
  });
}
