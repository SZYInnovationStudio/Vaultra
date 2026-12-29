import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zxing2/qrcode.dart';
import 'package:vaultra/core/totp.dart';
import 'package:vaultra/data/database.dart';
import 'package:vaultra/data/device.dart';
import 'package:vaultra/data/secret_service.dart';
import 'package:vaultra/providers/global_state.dart';

import 'core_test.dart' show FakeSafe, fixture, key;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Read a real QR image then generate the Microsoft-style code', () async {
    const uri =
        'otpauth://totp/Microsoft:personal%40example.com?issuer=Microsoft&secret=$key';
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
    final data = Enrollment.parse(await Device.scan(img.encodePng(image)));
    final stride = image.width + 8;
    final plane = Uint8List(stride * image.height);
    for (final pixel in image) {
      plane[pixel.y * stride + pixel.x] = pixel.r.toInt();
    }
    expect(await Device.frame(plane, image.width, image.height, stride), uri);
    expect(data.issuer, 'Microsoft');
    expect(data.spec.generate(decodeKey(data.secret), 59), '287082');
    await expectLater(Device.scan(utf8.encode('no image')), throwsA(Issue.qr));
  });

  test('All localized resources cover the same keys', () {
    Set<String> keys(String locale) =>
        (jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync()) as Map)
            .keys
            .cast<String>()
            .where((s) => !s.startsWith('@'))
            .toSet();
    expect(keys('zh'), keys('en'));
    expect(keys('zh_TW'), keys('en'));
  });

  test(
    'Lock survives restart, enforces retry delay, can be disabled',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance(), safe = FakeSafe();
      final db = VaultDb(NativeDatabase.memory());
      addTearDown(db.close);
      final first = GlobalState(db, safe, prefs);
      await first.init();
      expect(first.locked, isFalse);
      await first.configure(Gate.pin, '0456');
      first.dispose();
      final g = GlobalState(db, safe, prefs);
      await g.init();
      addTearDown(g.dispose);
      expect(g.locked, isTrue);
      await g.verify('0456');
      await g.configure(Gate.pattern, '0385');
      g.didChangeAppLifecycleState(AppLifecycleState.paused);
      g.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(g.locked, isTrue);
      for (var i = 0; i < 4; i++) {
        await expectLater(g.verify('1234'), throwsA(Issue.auth));
      }
      await expectLater(g.verify('1234'), throwsA(Issue.wait));
      await expectLater(g.verify('0385'), throwsA(Issue.wait));
      await prefs.setInt('until', 0);
      await g.verify('0385');
      await g.configure(Gate.off, '');
      g.didChangeAppLifecycleState(AppLifecycleState.paused);
      g.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(g.locked, isFalse);
    },
  );

  test('Backup writes to the selected folder, retries changes and restores with the same password', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance(), safe = FakeSafe();
    final db = VaultDb(NativeDatabase.memory());
    addTearDown(db.close);
    final state = GlobalState(db, safe, prefs);
    await state.init();
    addTearDown(state.dispose);
    final dir = await Directory.systemTemp.createTemp('vaultra-test-');
    addTearDown(() => dir.delete(recursive: true));
    final item = await fixture(state.secrets);
    await state.save(item);
    await state.backup(directory: dir.path, password: 'testing-可移植備份');
    final file = dir.listSync().whereType<File>().single;
    expect(file.path, endsWith('.vaultra'));
    expect(state.lastPath, dir.path);
    expect(state.size, file.lengthSync());
    expect(prefs.getKeys().map(prefs.get).join(), isNot(contains('testing-')));
    await state.set('policy', Policy.changes.index);
    await state.remove(item.id);
    while (state.busy) {
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    expect(dir.listSync(), hasLength(2));
    await state.set('policy', Policy.off.index);
    await state.restore(file.readAsBytesSync(), 'testing-可移植備份', true);
    expect(await state.secrets.code(state.items.single, 59), '287082');
    await expectLater(
      SecretService.connect(FakeSafe(), empty: false),
      throwsA(Issue.storage),
    );
  }, timeout: const Timeout(Duration(minutes: 2)));
}
