import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart' show Switch;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaultra/data/database.dart';
import 'package:vaultra/l10n/strings.dart';
import 'package:vaultra/core/totp.dart' show Issue;
import 'package:vaultra/providers/global_state.dart';
import 'package:vaultra/main.dart';

import 'core_test.dart' show FakeSafe;
import 'ui_test.dart' show boot;

const _quick = MethodChannel('cn.szystudio.vaultra/quick');

Map<String, Object?> panel({
  String locale = 'en',
  int count = 3,
  bool mask = true,
  double scale = 1.0,
}) => {
  'locale': locale,
  'seed': 0xff007aff,
  'black': false,
  'style': 0,
  'mode': 1,
  'token': 9,
  'font': '',
  'scale': scale,
  'masked': mask,
  'items': [
    for (int i = 0; i < count; i++)
      {
        'id': 'id$i',
        'title': ['Example', 'Studio', 'Personal'][i],
        'detail': 'user@example.com',
        'digits': 6,
        'period': 30,
      },
  ],
};

void main() {
  testWidgets('Locked startup defers the dashboard until a successful unlock', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({'locale': 'en', 'setupStep': 4});
    final db = VaultDb(NativeDatabase.memory());
    addTearDown(db.close);
    final prefs = await SharedPreferences.getInstance();
    final safe = FakeSafe();
    final first = GlobalState(db, safe, prefs);
    await first.init();
    await first.configure(Gate.pin, '3079');
    first.dispose();
    final state = GlobalState(db, safe, prefs);
    await state.init();
    await t.pumpWidget(
      ProviderScope(
        overrides: [globalProvider.overrideWith((ref) => state)],
        child: const Vaultra(),
      ),
    );
    await t.pumpAndSettle();
    expect(find.byType(LockView), findsOneWidget);
    expect(find.byType(Shell, skipOffstage: false), findsNothing);
    await t.enterText(find.byType(EditableText).last, '3079');
    await t.pumpAndSettle();
    expect(find.byType(Shell), findsOneWidget);
    expect(find.byType(LockView), findsNothing);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Desktop controls default to off and explain the silent startup dependency',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(1160, 1350);
      addTearDown(t.view.reset);
      SharedPreferences.setMockInitialValues({'locale': 'en', 'setupStep': 4});
      final db = VaultDb(NativeDatabase.memory());
      addTearDown(db.close);
      final g = GlobalState(
        db,
        FakeSafe(),
        await SharedPreferences.getInstance(),
      );
      await g.init();
      final desktop = DesktopSession(g);
      final calls = <MethodCall>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        DesktopSession.channel,
        (m) async {
          calls.add(m);
          return null;
        },
      );
      await desktop.start(login: true);
      expect(calls, isEmpty);
      await t.pumpWidget(
        DesktopScope(
          session: desktop,
          child: ProviderScope(
            overrides: [globalProvider.overrideWith((ref) => g)],
            child: const Vaultra(),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Settings').last);
      await t.pumpAndSettle();
      final tray = find.byKey(const ValueKey(DesktopSession.trayKey));
      final auto = find.byKey(const ValueKey(DesktopSession.startupKey));
      final silent = find.byKey(const ValueKey(DesktopSession.silentKey));
      await t.scrollUntilVisible(
        tray,
        180,
        scrollable: find.byType(Scrollable).last,
      );
      await t.pumpAndSettle();
      Future<void> toggle(Finder control) async {
        await t.ensureVisible(control);
        await t.pumpAndSettle();
        await t.tap(control);
        await t.pumpAndSettle();
      }

      final noAuth = find.byKey(const ValueKey(DesktopSession.withoutAuthKey));
      expect(t.widget<Switch>(tray).value, isFalse);
      expect(t.widget<Switch>(noAuth).value, isFalse);
      await toggle(tray);
      await t.ensureVisible(silent);
      await t.pumpAndSettle();
      expect(t.widget<Switch>(silent).onChanged, isNull);
      expect(find.textContaining('Turn on both'), findsOneWidget);
      await toggle(auto);
      await toggle(silent);
      expect(desktop.silent, isTrue);
      expect(t.widget<Switch>(noAuth).onChanged, isNull);
      await g.configure(Gate.pin, '7283');
      await t.pumpAndSettle();
      await toggle(noAuth);
      expect(g.trayWithoutAuth, isFalse);
      await t.enterText(find.byType(EditableText).last, '7283');
      await t.pumpAndSettle();
      await t.tap(find.text('Set up').last);
      await t.pumpAndSettle();
      expect(g.trayWithoutAuth, isTrue);
      await toggle(noAuth);
      expect(g.trayWithoutAuth, isFalse);
      expect(desktop.silent, isTrue);
      expect(calls.map((e) => e.method), containsAll(['tray', 'startup']));
      await toggle(auto);
      expect(desktop.enabled(DesktopSession.silentKey), isFalse);
      await t.ensureVisible(find.text('Exit Vaultra'));
      await t.pumpAndSettle();
      await t.tap(find.text('Exit Vaultra'));
      await t.pumpAndSettle();
      expect(calls.last.method, 'quit');
      desktop.dispose();
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'First launch must become visible before login can start silently',
    (t) async {
      final g = await boot(t, empty: true);
      final calls = <String>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        DesktopSession.channel,
        (m) async {
          calls.add(m.method);
          if (m.method == 'registered') return true;
          return null;
        },
      );
      final setup = DesktopSession(g);
      await setup.start(login: false);
      await setup.change(DesktopSession.silentKey, true);
      expect(setup.silent, isFalse);
      await setup.change(DesktopSession.trayKey, true);
      await setup.change(DesktopSession.startupKey, true);
      await setup.change(DesktopSession.silentKey, true);
      await setup.handle(const MethodCall('shown'));
      expect(setup.enabled(DesktopSession.readyKey), isFalse);
      setup.dispose();
      for (final login in [true, false, true]) {
        calls.clear();
        final desktop = DesktopSession(g);
        final shouldHide = login && desktop.enabled(DesktopSession.readyKey);
        await desktop.start(login: login);
        expect(calls.contains('silent'), shouldHide);
        if (!shouldHide) await desktop.handle(const MethodCall('shown'));
        desktop.dispose();
      }
      final desktop = DesktopSession(g);
      await desktop.change(DesktopSession.trayKey, false);
      expect(desktop.silent, isFalse);
      expect(desktop.enabled(DesktopSession.readyKey), isFalse);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Failed registration never enables startup or silent mode', (
    t,
  ) async {
    final g = await boot(t, empty: true);
    final desktop = DesktopSession(g);
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      DesktopSession.channel,
      (call) async {
        if (call.method == 'startup') throw PlatformException(code: 'startup');
        return null;
      },
    );
    await desktop.start(login: false);
    await desktop.change(DesktopSession.trayKey, true);
    await expectLater(
      desktop.change(DesktopSession.startupKey, true),
      throwsA(isA<PlatformException>()),
    );
    expect(desktop.enabled(DesktopSession.startupKey), isFalse);
    expect(desktop.canStartSilent, isFalse);
    expect(desktop.silent, isFalse);
    desktop.dispose();
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Tray requires unlock and only accepts current favorites from the active session',
    (t) async {
      final g = await boot(t);
      final d = DesktopSession(g);
      final calls = <MethodCall>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        DesktopSession.channel,
        (m) async {
          calls.add(m);
          return null;
        },
      );
      String? clipboard;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (m) async {
          if (m.method == 'Clipboard.setData') {
            clipboard = (m.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await d.start(login: false);
      await d.change(DesktopSession.trayKey, true);
      await d.change(DesktopSession.maskKey, true);
      await g.configure(Gate.pin, '2604');
      await d.handle(const MethodCall('hidden'));
      expect(g.foreground, isFalse);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await t.pumpAndSettle();
      expect(g.locked, isTrue);
      await d.handle(const MethodCall('open', 7));
      expect(calls.last.method, 'present');
      expect(calls.map((m) => m.method), isNot(contains('unlock')));
      final challenge = calls.last.arguments as Map;
      expect(challenge['locked'], isTrue);
      expect(challenge['items'], isEmpty);
      expect(challenge['pinLength'], 4);
      expect(challenge.toString(), isNot(contains('2604')));
      final first = g.favorites().first;
      final code = MethodCall('code', [7, first.id]);
      final copy = MethodCall('copy', [7, first.id]);
      expect(await d.handle(copy), isNull);
      expect(await d.handle(const MethodCall('verify', [7, '1234'])), 'auth');
      expect(g.prefs.getInt('failures'), 1);
      expect(await d.handle(code), isNull);
      expect(await d.handle(const MethodCall('verify', [8, '2604'])), isNull);
      expect(await d.handle(const MethodCall('verify', [7, '2604'])), isTrue);
      expect(g.foreground, isFalse);
      expect(g.locked, isTrue);
      expect(calls.last.method, 'present');
      final snapshot = calls.last.arguments as Map;
      expect(
        (snapshot['items'] as List).map((e) => e['id']),
        g.favorites().map((e) => e.id),
      );
      expect(snapshot.toString(), isNot(contains(first.sealedKey)));
      expect(
        await d.handle(
          MethodCall('copy', [
            7,
            g.items.firstWhere((e) => !g.favorites().contains(e)).id,
          ]),
        ),
        isNull,
      );
      expect(await d.handle(code), isNull);
      expect(await d.handle(copy), isTrue);
      expect(clipboard, matches(RegExp(r'^\d{6}$')));
      expect(await d.handle(code), isA<String>());
      expect(g.favorites().first.uses, first.uses + 1);
      await d.handle(const MethodCall('closed'));
      expect(await d.handle(code), isNull);
      await d.handle(const MethodCall('open', 8));
      expect(await d.handle(copy), isNull);
      expect((calls.last.arguments as Map)['locked'], isTrue);
      expect(await d.handle(MethodCall('copy', [8, first.id])), isNull);
      await d.handle(const MethodCall('shown'));
      expect(g.foreground, isTrue);
      expect(g.locked, isTrue);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await g.verify('2604');
      await t.pumpAndSettle();
      await d.handle(const MethodCall('open', 9));
      expect((calls.last.arguments as Map)['locked'], isNull);
      g.lock();
      expect(calls.last.method, 'dismiss');
      expect(await d.handle(MethodCall('code', [8, first.id])), isNull);
      d.dispose();
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Secure opt-in only admits favorites and a new lock revokes it', (
    t,
  ) async {
    final g = await boot(t);
    await g.set(DesktopSession.trayKey, true);
    await g.configure(Gate.pin, '1357');
    final item = g.favorites().first;
    final other = g.items.firstWhere((i) => !g.favorites().contains(i));
    await g.prefs.setBool(DesktopSession.withoutAuthKey, true);
    g.lock();
    final blocked = TrayAccess(g);
    expect(blocked.granted, isFalse);
    await expectLater(g.setTrayWithoutAuth(true), throwsA(Issue.auth));
    await g.verify('1357');
    await g.setTrayWithoutAuth(true);
    g.lock();
    final access = TrayAccess(g);
    expect(access.granted, isTrue);
    expect(await access.code(item.id), matches(RegExp(r'^\d{6}$')));
    expect(await access.code(other.id), isNull);
    expect(await access.copy(other.id), isFalse);
    expect(g.locked, isTrue);
    access.close();
    expect(await access.code(item.id), isNull);
    final restored = GlobalState(g.db, g.safe, g.prefs);
    await restored.init();
    expect(restored.locked, isTrue);
    expect(TrayAccess(restored).granted, isTrue);
    restored.dispose();
    await g.verify('1357');
    await g.configure(Gate.pin, '5073');
    g.lock();
    expect(TrayAccess(g).granted, isFalse);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Tray shares the main PIN retry limit', (t) async {
    final g = await boot(t);
    await g.set(DesktopSession.trayKey, true);
    await g.configure(Gate.pin, '1357');
    g.lock();
    final labels = lookupStrings(const Locale('en'));
    for (int i = 0; i < 5; i++) {
      final attempt = TrayAccess(g);
      await expectLater(
        attempt.verify('2468', labels, hello: false),
        throwsA(i == 4 ? Issue.wait : Issue.auth),
      );
      attempt.close();
    }
    await expectLater(g.verify('1357'), throwsA(Issue.wait));
    expect(g.locked, isTrue);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('A dismissed Hello challenge cannot authorize a new window', (
    t,
  ) async {
    final answer = Completer<bool>();
    var enrollment = true;
    final g = await boot(
      t,
      prompt: (s, {required deviceCredential}) async =>
          enrollment ? true : answer.future,
    );
    final labels = lookupStrings(const Locale('en'));
    await g.set(DesktopSession.trayKey, true);
    await g.configure(Gate.pin, '1234');
    await g.authenticate(labels, enroll: true);
    enrollment = false;
    g.lock();
    final first = TrayAccess(g);
    final verify = first.verify('', labels, hello: true);
    first.close();
    answer.complete(true);
    await expectLater(verify, throwsA(Issue.auth));
    final second = TrayAccess(g);
    expect(second.granted, isFalse);
    await second.verify('1234', labels, hello: false);
    expect(second.granted, isTrue);
    expect(g.locked, isTrue);
    final third = TrayAccess(g);
    await third.verify('', labels, hello: true);
    expect(third.granted, isTrue);
    expect(g.locked, isTrue);
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Quick PIN auto-submits, clears errors and reveals only on new snapshot',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(364, 420);
      addTearDown(t.view.reset);
      final calls = <MethodCall>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(_quick, (
        m,
      ) async {
        calls.add(m);
        if (m.method == 'verify') {
          return (m.arguments as List)[1] == '2604' ? true : 'auth';
        }
        return null;
      });
      await t.pumpWidget(
        QuickView({...panel(), 'locked': true, 'pinLength': 4}),
      );
      await t.pumpAndSettle();
      expect(find.byType(CodeLine), findsNothing);
      expect(find.text('Example'), findsNothing);
      final field = find.byType(EditableText);
      expect(t.widget<EditableText>(field).focusNode.hasFocus, isTrue);
      await t.enterText(field, '11');
      await t.pumpAndSettle();
      expect(calls.where((m) => m.method == 'verify'), isEmpty);
      await t.enterText(field, '1111');
      await t.pumpAndSettle();
      expect(t.widget<EditableText>(field).controller.text, isEmpty);
      expect(find.textContaining('Incorrect code'), findsOneWidget);
      await t.enterText(field, '2604');
      await t.pumpAndSettle();
      expect(calls.lastWhere((m) => m.method == 'verify').arguments, [
        9,
        '2604',
      ]);
      expect(find.byType(CodeLine), findsNothing);
      await t.pumpWidget(QuickView(panel()));
      await t.pumpAndSettle();
      expect(find.byType(CodeLine), findsNWidgets(3));
      expect(field, findsNothing);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(calls.last.method, 'copy');
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Quick view reuses CodeLine, masks, copies, remasks and dismisses by keyboard',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(364, 420);
      addTearDown(t.view.reset);
      final calls = <MethodCall>[];
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(_quick, (
        m,
      ) async {
        calls.add(m);
        if (m.method == 'copy') return true;
        if (m.method == 'code') return '123456';
        return null;
      });
      final data = panel();
      (data['items'] as List).first['title'] = 'GitHub';
      await t.pumpWidget(QuickView(data));
      await t.pumpAndSettle();
      expect(
        calls.map((call) => call.method),
        containsAllInOrder(['resize', 'paint']),
      );
      expect(
        find.image(const AssetImage('assets/services/github.png')),
        findsOneWidget,
      );
      expect(find.byType(CodeLine), findsNWidgets(3));
      expect(find.text('••••••'), findsNWidgets(3));
      expect(calls.where((m) => m.method == 'code'), isEmpty);
      await t.sendKeyEvent(LogicalKeyboardKey.enter);
      await t.pumpAndSettle();
      expect(calls.firstWhere((m) => m.method == 'copy').arguments, [9, 'id0']);
      expect(find.text('123 456'), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      expect(find.text('••••••'), findsNWidgets(3));
      await t.tap(find.text('Copy').first);
      await t.pumpAndSettle();
      expect(find.text('123 456'), findsOneWidget);
      await t.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await t.pumpAndSettle();
      await t.sendKeyEvent(LogicalKeyboardKey.space);
      await t.pumpAndSettle();
      expect(calls.lastWhere((m) => m.method == 'copy').arguments, [9, 'id1']);
      await t.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(calls.last.method, 'dismiss');
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Tray empty state and code display support all three languages at large type',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(364, 400);
      addTearDown(t.view.reset);
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        _quick,
        (m) async => m.method == 'code' ? '123456' : null,
      );
      for (final locale in ['zh-CN', 'zh-TW', 'en']) {
        await t.pumpWidget(
          QuickView(panel(locale: locale, count: 0), key: UniqueKey()),
        );
        await t.pumpAndSettle();
        expect(find.byType(CodeLine), findsNothing);
        expect(
          find.text(
            {
              'zh-CN': '还没有常用账户',
              'zh-TW': '尚無常用帳戶',
              'en': 'No favorites yet',
            }[locale]!,
          ),
          findsOneWidget,
        );
        await t.pumpWidget(
          QuickView(
            panel(locale: locale, count: 2, mask: false, scale: 1.4),
            key: UniqueKey(),
          ),
        );
        await t.pumpAndSettle();
        expect(find.text('123 456'), findsNWidgets(2));
      }
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
