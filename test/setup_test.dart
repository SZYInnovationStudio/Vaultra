import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaultra/data/database.dart';
import 'package:vaultra/data/secret_service.dart';
import 'package:vaultra/providers/global_state.dart';
import 'package:vaultra/main.dart';

import 'ui_test.dart' show boot;
import 'core_test.dart' show FakeSafe, fixture;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Empty existing vault bypasses setup, new installs resume only unfinished steps', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = VaultDb(NativeDatabase.memory());
    final existing = FakeSafe();
    await SecretService.connect(existing, empty: true);
    final old = GlobalState(db, existing, prefs);
    await old.init();
    expect(old.setupStep, 4);
    old.dispose();
    await prefs.clear();
    final safe = FakeSafe();
    final fresh = GlobalState(db, safe, prefs);
    await fresh.init();
    expect(fresh.setupStep, GlobalState.welcomeStep);
    await fresh.advanceSetup(0);
    expect(fresh.setupStep, 0);
    await fresh.set('glass', 2);
    await fresh.advanceSetup(1);
    fresh.dispose();
    final resumed = GlobalState(db, safe, prefs);
    await resumed.init();
    expect(resumed.setupStep, 1);
    expect(resumed.prefs.getInt('glass'), 2);
    await resumed.advanceSetup(4);
    await resumed.save(await fixture(resumed.secrets));
    expect(resumed.nudge, false);
    resumed.dispose();
    final done = GlobalState(db, safe, prefs);
    await done.init();
    expect(done.setupStep, 4);
    done.dispose();
    await db.close();
  });

  testWidgets(
    'Skip all from the first page keeps defaults and opens the dashboard',
    (t) async {
      final g = await boot(t, empty: true, fresh: true, width: 360);
      await t.tap(find.byKey(const ValueKey('startSetup')));
      await t.pumpAndSettle();
      expect(find.text('Make Vaultra yours'), findsOneWidget);
      expect(find.text('Live preview'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('skipSetup')));
      await t.pumpAndSettle();
      expect(g.setupStep, 4);
      expect(g.gate, Gate.off);
      expect(g.prefs.getBool('autoUpdates') ?? false, false);
      expect(g.prefs.getInt('updateCheck'), isNull);
      expect(find.text('Add account'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Setup supports live preview, back, skip, app lock and manual entry',
    (t) async {
      final g = await boot(t, empty: true, fresh: true, width: 1080);
      await t.tap(find.text('Start setup'));
      await t.pumpAndSettle();
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f.last);
        await t.pumpAndSettle();
        await t.tap(f.last);
        await t.pumpAndSettle();
      }

      final next = find.byKey(const ValueKey('setupNext'));
      final skip = find.byKey(const ValueKey('skipStep'));
      await tap(find.text('Dark'));
      expect(g.prefs.getInt('mode'), 2);
      await tap(find.text('More appearance settings'));
      expect(find.byType(ThemeSettings), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(next);
      expect(g.setupStep, 1);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(g.setupStep, 0);
      expect(g.prefs.getInt('mode'), 2);
      await tap(skip);
      await tap(find.text('PIN'));
      for (final label in ['Continue', 'Save']) {
        await t.enterText(find.byType(EditableText).last, '0352');
        await tap(find.text(label));
      }
      expect(g.gate, Gate.pin);
      await tap(next);
      expect(find.text('Check automatically'), findsOneWidget);
      await tap(skip);
      expect(find.text('Restore a backup'), findsOneWidget);
      await tap(find.text('Enter a key manually'));
      expect(find.byType(Editor), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tap(next);
      expect(g.setupStep, 4);
      expect(g.gate, Gate.pin);
      expect(g.prefs.getInt('updateCheck'), isNull);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Small display and large type can skip from every page', (
    t,
  ) async {
    final g = await boot(t, empty: true, fresh: true, width: 338);
    t.view.physicalSize = const Size(338, 564);
    await g.set('followScale', false);
    await g.set('scale', 140);
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('skipWelcome')).hitTestable(),
      findsOneWidget,
    );
    await t.tap(find.byKey(const ValueKey('startSetup')));
    await t.pumpAndSettle();
    for (int i = 0; i < 4; i++) {
      expect(find.byKey(const ValueKey('skipSetup')), findsOneWidget);
      await t.tap(find.byKey(ValueKey(i == 3 ? 'skipSetup' : 'skipStep')));
      await t.pumpAndSettle();
      expect(g.setupStep, i + 1);
    }
    expect(g.gate, Gate.off);
    expect(g.prefs.getInt('updateCheck'), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Welcome skip bypasses the four steps and stays dismissed', (
    t,
  ) async {
    final g = await boot(t, empty: true, fresh: true, width: 921);
    t.view.physicalSize = const Size(921, 537);
    await t.pumpAndSettle();
    expect(find.text('Welcome to Vaultra'), findsOneWidget);
    expect(find.text('Start setup'), findsOneWidget);
    expect(find.text('Live preview'), findsNothing);
    expect(find.text('Make Vaultra yours'), findsNothing);
    await t.tap(find.text('Skip'));
    await t.pumpAndSettle();
    expect(find.text('Welcome to Vaultra'), findsNothing);
    expect(find.text('Add account'), findsOneWidget);
    expect(g.prefs.getInt('setupStep'), GlobalState.setupComplete);
    expect(g.gate, Gate.off);
    expect(g.prefs.getBool('autoUpdates') ?? false, isFalse);
    expect(g.prefs.getInt('updateCheck'), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Welcome and both actions are localized at narrow sizes', (
    t,
  ) async {
    final g = await boot(t, empty: true, fresh: true, width: 338);
    t.view.physicalSize = const Size(338, 540);
    await g.set('locale', 'zh-CN');
    await t.pumpAndSettle();
    expect(find.text('欢迎使用 Vaultra'), findsOneWidget);
    expect(find.text('跳过'), findsOneWidget);
    await g.set('locale', 'zh-TW');
    await t.pumpAndSettle();
    expect(find.text('歡迎使用 Vaultra'), findsOneWidget);
    await t.tap(find.text('開始設定'));
    await t.pumpAndSettle();
    expect(g.setupStep, 0);
    expect(find.byKey(const ValueKey('skipSetup')), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('About shows update controls without connecting by default', (
    t,
  ) async {
    final g = await boot(t, empty: true, width: 380);
    await t.tap(find.text('About').last);
    await t.pumpAndSettle();
    expect(find.text('Check for updates'), findsOneWidget);
    final channel = find.text('Update channel');
    await t.ensureVisible(channel);
    await t.pumpAndSettle();
    await t.tap(channel);
    await t.pumpAndSettle();
    await t.tap(find.text('Include prereleases'));
    await t.pumpAndSettle();
    expect(g.prefs.getBool('previewChannel'), isTrue);
    expect(g.prefs.getInt('updateCheck'), isNull);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
