import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

import 'export_samples.dart' as samples;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultra/l10n/strings.dart';

import 'core_test.dart' show key;
import 'ui_test.dart' show boot;

void main() {
  testWidgets(
    'external source guides, manual preview and explicit replacement',
    (t) async {
      final g = await boot(t, empty: true, width: 390);
      final s = lookupStrings(const Locale('en'));
      Future<void> tap(String text) async {
        final target = find.text(text).last;
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      await tap(s.backup);
      Future<void> open() async {
        await tap(s.importExternal);
        expect(find.text(s.chooseApp), findsOneWidget);
      }

      await open();
      final brands = <String>{};
      for (final title in [
        s.importGoogle,
        s.importLastPass,
        s.importOnePassword,
        s.importAegis,
        s.importProton,
        s.importBitwarden,
        s.importEnte,
        s.importStratum,
        s.importAndOtp,
        s.importRaivo,
        s.importTwoFas,
      ]) {
        await tap(title);
        expect(find.text(title), findsOneWidget);
        final logos = t
            .widgetList<Image>(find.byType(Image))
            .map((w) => w.image)
            .whereType<AssetImage>()
            .where((image) => image.assetName.startsWith('assets/import/'));
        expect(brands.add(logos.single.assetName), isTrue);
        expect(
          find.text(title == s.importGoogle ? s.importImage : s.importFilePick),
          findsOneWidget,
        );
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
      }
      expect(brands, hasLength(11));
      Future<void> manual(String label) async {
        await tap(s.importGeneric);
        await tap(s.importManual);
        await t.enterText(find.byType(EditableText).first, key);
        await t.enterText(find.byType(EditableText).at(1), label);
        await t.pumpAndSettle();
        await tap(s.importPreview);
        expect(find.text(label), findsOneWidget);
      }

      await manual('Test');
      expect(g.items, isEmpty);
      await tap(s.importAction);
      expect(g.items.single.account, 'Test');
      await tap(s.skip);
      await open();
      await manual('New');
      expect(find.textContaining(s.importExisting), findsOneWidget);
      await tap(s.replace);
      await tap(s.importAction);
      expect(find.text(s.confirmReplace), findsWidgets);
      await tap(s.cancel);
      expect(g.items.single.account, 'Test');
      await tap(s.importAction);
      await tap(s.confirmReplace);
      expect(g.items.single.account, 'New');
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'selected encrypted file prompts again after failure, clears the password and cancels safely',
    (t) async {
      final g = await boot(t, empty: true, width: 921);
      t.view.physicalSize = const Size(921, 504);
      final s = lookupStrings(const Locale('en'));
      final folder = Directory.systemTemp.createTempSync(
        'vaultra-import-test-',
      );
      final file = File('${folder.path}/sample.json')
        ..writeAsBytesSync(base64Decode(samples.enteFinal));
      addTearDown(() {
        file.deleteSync();
        folder.deleteSync();
      });
      const channel = MethodChannel('plugins.flutter.io/file_selector');
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        expect(call.method, 'openFile');
        return [file.path];
      });
      Future<void> tap(String text) async {
        final target = find.text(text).last;
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      Future<void> waitFor(String label) async {
        // File IO and the decryption isolate advance in real time, independent
        // of the test binding's frame clock.
        for (var i = 0; i < 400 && find.text(label).evaluate().isEmpty; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 40)),
          );
          await t.pumpAndSettle();
        }
        expect(find.text(label), findsWidgets);
      }

      await tap(s.backup);
      await tap(s.importExternal);
      await tap(s.importEnte);
      await tap(s.importFilePick);
      await waitFor(s.importUnlock);
      await t.enterText(find.byType(EditableText), 'incorrect');
      await tap(s.importUnlock);
      await waitFor(s.wrongPassword);
      expect(
        t.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
      await t.enterText(find.byType(EditableText), 'demo 导入');
      await tap(s.importUnlock);
      await waitFor(s.importAction);
      expect(find.text('alice'), findsOneWidget);
      expect(g.items, isEmpty);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text(s.importFilePick), findsOneWidget);
      expect(g.items, isEmpty);
      expect(
        g.prefs.getKeys().any((k) => g.prefs.get(k) == 'demo 导入'),
        isFalse,
      );
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
