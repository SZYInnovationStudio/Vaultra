import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/native.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:prism_ui/prism_ui.dart';
import 'package:vaultra/data/database.dart';
import 'package:vaultra/providers/global_state.dart';
import 'package:vaultra/main.dart';

import 'core_test.dart' show FakeSafe, fixture;

Future<GlobalState> boot(
  WidgetTester tester, {
  bool empty = false,
  bool fresh = false,
  double width = 1100,
  AuthPrompt? prompt,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 850);
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'locale': 'en',
    if (!fresh) 'setupStep': GlobalState.setupComplete,
  });
  await initializeDateFormatting();
  final db = VaultDb(NativeDatabase.memory());
  final prefs = await SharedPreferences.getInstance();
  final g = prompt == null
      ? GlobalState(db, FakeSafe(), prefs)
      : GlobalState(db, FakeSafe(), prefs, prompt: prompt);
  await g.init();
  if (!empty) {
    for (int i = 0; i < 5; i++) {
      await g.save(
        (await fixture(g.secrets)).copyWith(issuer: 'Microsoft $i', uses: i),
      );
    }
    await g.skip();
  }
  addTearDown(db.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [globalProvider.overrideWith((ref) => g)],
      child: const Vaultra(),
    ),
  );
  await tester.pumpAndSettle();
  return g;
}

void main() {
  testWidgets('set a PIN and require it to unlock and disable the gate', (
    t,
  ) async {
    final g = await boot(t, empty: true, width: 375);
    await t.tap(find.text('Settings').last);
    await t.pumpAndSettle();
    await t.tap(find.byType(Switch).first);
    await t.pumpAndSettle();
    Future<void> enter(String action) async {
      await t.enterText(find.byType(EditableText).last, '2567');
      await t.pumpAndSettle();
      await t.tap(find.text(action).last);
      await t.pumpAndSettle();
    }

    await enter('Continue');
    await enter('Save');
    expect(g.gate, Gate.pin);
    g.lock();
    await t.pumpAndSettle();
    expect(find.text('Unlock'), findsNothing);
    expect(find.text('Reset'), findsNothing);
    await t.enterText(find.byType(EditableText).last, '2567');
    await t.pumpAndSettle();
    expect(g.locked, isFalse);
    await t.tap(find.byType(Switch).first);
    await t.pumpAndSettle();
    await enter('Turn off app lock');
    expect(g.gate, Gate.off);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('narrow dashboard, dark styles and account actions', (t) async {
    final g = await boot(t, width: 350);
    await g.set('mode', 2);
    for (final style in ColorStyle.values) {
      await g.set('style', style.index);
      await t.pumpAndSettle();
    }
    await t.longPress(find.text('Microsoft 0').first);
    await t.pumpAndSettle();
    await t.tap(find.text('Unpin').last);
    await t.pumpAndSettle();
    expect(g.items.last.pinned, isFalse);
    await t.tap(find.text('Backups').last);
    await t.pumpAndSettle();
    await t.tap(find.text('Back up now'));
    await t.pumpAndSettle();
    expect(find.text('Choose folder'), findsWidgets);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'wide and narrow home, favorites limited to three, settings and lock',
    (t) async {
      final g = await boot(t);
      expect(find.byType(NavigationSidebar), findsOneWidget);
      expect(find.byType(CodeLine), findsNWidgets(8));
      expect(find.text('Microsoft 4'), findsNWidgets(2));
      t.view.physicalSize = const Size(390, 850);
      await t.pumpAndSettle();
      expect(find.byType(NavigationDock), findsOneWidget);
      await t.tap(find.text('Settings').last);
      await t.pumpAndSettle();
      expect(find.text('App lock'), findsOneWidget);
      await g.set('locale', 'zh-TW');
      await t.pumpAndSettle();
      expect(find.text('進入密碼'), findsOneWidget);
      await g.set('locale', 'zh-CN');
      await t.pumpAndSettle();
      expect(find.text('进入密码'), findsOneWidget);
      await g.configure(Gate.pin, '0123');
      g.didChangeAppLifecycleState(AppLifecycleState.paused);
      g.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(find.byType(LockView), findsOneWidget);
      await g.verify('0123');
      await t.pumpAndSettle();
      expect(find.byType(LockView), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets('empty, manual entry, nudge once, return to codes', (t) async {
    final g = await boot(t, empty: true);
    expect(g.locked, isFalse);
    await t.tap(find.text('Add account'));
    await t.pumpAndSettle();
    await t.tap(find.text('Enter a key manually'));
    await t.pumpAndSettle();
    await t.enterText(
      find.byType(EditableText).first,
      'otpauth://totp/Microsoft:user?secret=JBSWY3DPEHPK3PXP',
    );
    await t.pumpAndSettle();
    expect(find.text('Review account'), findsOneWidget);
    await t.ensureVisible(find.text('Save'));
    await t.pumpAndSettle();
    await t.tap(find.text('Save'));
    await t.pumpAndSettle();
    expect(g.items, hasLength(1));
    expect(find.text('Maybe later'), findsOneWidget);
    await t.tap(find.text('Maybe later'));
    await t.pumpAndSettle();
    expect(find.byType(CodeLine), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('narrow add page and timed fallback', (t) async {
    await boot(t, empty: true, width: 360);
    await t.tap(find.text('Add account'));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 13));
    await t.pumpAndSettle();
    expect(find.byType(EditableText), findsWidgets);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
