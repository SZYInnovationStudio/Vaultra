import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image/image.dart' as img;
import 'package:prism_ui/prism_ui.dart';
import 'package:vaultra/core/totp.dart';
import 'package:vaultra/data/database.dart';
import 'package:vaultra/data/device.dart';
import 'package:vaultra/l10n/strings.dart';
import 'package:vaultra/main.dart';
import 'package:vaultra/providers/global_state.dart';

import 'core_test.dart' show FakeSafe;
import 'ui_test.dart' show boot;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Slide moves both pages according to tab order on phone and desktop',
    (t) async {
      final g = await boot(t, width: 390);
      await g.set('slide', true);
      await t.pumpAndSettle();
      for (final width in [390.0, 1100.0]) {
        t.view.physicalSize = Size(width, 850);
        await t.pumpAndSettle();
        final codes = find.byKey(const PageStorageKey('codes'));
        final settings = find.byKey(const PageStorageKey('settings'));
        final x = t.getCenter(codes).dx;
        for (final forward in [true, false]) {
          await t.tap(find.text(forward ? 'Settings' : 'Codes').last);
          await t.pump();
          await t.pump(const Duration(milliseconds: 95));
          expect(t.getCenter(codes).dx, lessThan(x));
          expect(t.getCenter(settings).dx, greaterThan(x));
          expect(
            t.getCenter(forward ? settings : codes).dx,
            closeTo(x, width * .45),
          );
          await t.pumpAndSettle();
          expect(t.getCenter(forward ? settings : codes).dx, closeTo(x, .1));
        }
      }
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Theme preview slides back to the first tab from the left', (
    t,
  ) async {
    final g = await boot(t, width: 390);
    await g.set('slide', true);
    await t.pumpAndSettle();
    for (final label in ['Settings', 'Theme']) {
      await t.tap(find.text(label).last);
      await t.pumpAndSettle();
    }
    final theme = find.byType(ThemeSettings);
    Finder preview(int index) => find.descendant(
      of: theme,
      matching: find.byWidgetPredicate(
        (w) => w is GestureDetector && w.key == ValueKey(index),
      ),
    );
    final x = t.getCenter(preview(0)).dx;
    await t.tap(preview(0));
    await t.pumpAndSettle();
    expect(preview(1), findsOneWidget);
    await t.tap(
      find.descendant(
        of: theme,
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == 'Codes',
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 95));
    expect(t.getCenter(preview(0)).dx, lessThan(x));
    expect(t.getCenter(preview(1)).dx, greaterThan(x));
    await t.pumpAndSettle();
    expect(t.getCenter(preview(0)).dx, closeTo(x, .1));
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Pinned titles fade the scrolling page and keep focused controls clear',
    (t) async {
      final g = await boot(t, width: 390);
      t.view.padding = const FakeViewPadding(top: 30);
      await t.pumpAndSettle();
      await t.tap(find.text('Settings').last);
      await t.pumpAndSettle();
      final shade = find.byKey(const ValueKey('pageShade'));
      for (final mobile in [true, false]) {
        if (!mobile) {
          t.view.padding = FakeViewPadding.zero;
          t.view.physicalSize = const Size(921, 504);
          await g.set('mode', 2);
          await t.pumpAndSettle();
        }
        final start = t.getRect(shade);
        expect(start.top, 0);
        expect(start.height, mobile ? 102 : 78);
        final box = t.widget<DecoratedBox>(shade).decoration as BoxDecoration;
        final gradient = box.gradient! as LinearGradient;
        expect(gradient.begin, Alignment.topCenter);
        expect(gradient.end, Alignment.bottomCenter);
        expect(gradient.colors.last.a, 0);
        for (var i = 1; i < gradient.colors.length; i++) {
          expect(
            gradient.colors[i].a,
            lessThanOrEqualTo(gradient.colors[i - 1].a),
          );
        }
        final theme = find.text('Theme');
        await t.ensureVisible(theme);
        await t.pumpAndSettle();
        expect(t.getTopLeft(theme).dy, greaterThanOrEqualTo(start.bottom - 1));
        expect(theme.hitTestable(), findsOneWidget);
        await t.drag(
          find.byKey(const PageStorageKey('settings')),
          const Offset(0, -92),
        );
        await t.pumpAndSettle();
        expect(t.getRect(shade), start);
        expect(t.getTopLeft(theme).dy, lessThan(start.bottom));
      }
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
  test(
    'Local image color sampling discards transparent pixels and invalid data',
    () {
      final image = img.Image(width: 35, height: 32, numChannels: 4);
      img.fillRect(
        image,
        x1: 0,
        y1: 0,
        x2: 17,
        y2: 25,
        color: img.ColorRgba8(56, 121, 195, 255),
      );
      expect(Device.sampleColor(img.encodePng(image)), 0xff3879c3);
      expect(() => Device.sampleColor(Uint8List(20)), throwsA(Issue.wallpaper));
    },
  );

  test(
    'Standalone biometric login survives restarts and ignores stale replies',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance(), safe = FakeSafe();
      final db = VaultDb(NativeDatabase.memory());
      addTearDown(db.close);
      final s = lookupStrings(const Locale('en'));
      var allow = false;
      final initial = GlobalState(
        db,
        safe,
        prefs,
        prompt: (_, {required deviceCredential}) async => allow,
      );
      await initial.init();
      await expectLater(
        initial.authenticate(s, enroll: true),
        throwsA(Issue.bio),
      );
      expect(initial.gate, Gate.off);
      allow = true;
      await initial.authenticate(s, enroll: true);
      initial.dispose();
      final pending = Completer<bool>();
      final state = GlobalState(
        db,
        safe,
        prefs,
        prompt: (_, {required deviceCredential}) => pending.future,
      );
      await state.init();
      addTearDown(state.dispose);
      expect(state.gate, Gate.biometric);
      expect(state.fallback, isNull);
      expect(state.locked, isTrue);
      await expectLater(state.verify(''), throwsA(Issue.auth));
      final stale = state.authenticate(s, unlock: true);
      await expectLater(
        state.authenticate(s, unlock: true),
        throwsA(Issue.auth),
      );
      state.didChangeAppLifecycleState(AppLifecycleState.paused);
      state.didChangeAppLifecycleState(AppLifecycleState.resumed);
      pending.complete(true);
      await expectLater(stale, throwsA(Issue.bio));
      expect(state.locked, isTrue);
      await state.authenticate(s, unlock: true);
      expect(state.locked, isFalse);
      await state.configure(Gate.pattern, '0814');
      await state.authenticate(s, enroll: true);
      expect(state.fallback, Gate.pattern);
      state.lock();
      await expectLater(state.verify('4523'), throwsA(Issue.auth));
      expect(state.locked, isTrue);
      await state.verify('0814');
      expect(state.locked, isFalse);
    },
  );

  testWidgets(
    'Enroll without app PIN, auto prompt, cancel, retry and verify before disabling',
    (t) async {
      int attempts = 0;
      bool accept = true;
      final g = await boot(
        t,
        empty: true,
        width: 390,
        prompt: (_, {required deviceCredential}) async {
          attempts++;
          return accept;
        },
      );
      Future<void> tap(Finder f) async {
        await t.tap(f.last);
        await t.pumpAndSettle();
      }

      await tap(find.text('Settings'));
      await tap(find.text('Windows Hello'));
      expect(find.byType(EditableText), findsNothing);
      await tap(find.text('Set up'));
      expect(attempts, 1);
      expect(g.gate, Gate.biometric);
      accept = false;
      g.lock();
      await t.pumpAndSettle();
      expect(attempts, 2);
      expect(g.locked, isTrue);
      expect(find.byType(EditableText), findsNothing);
      await g.set('mode', 2);
      await t.pumpAndSettle();
      expect(attempts, 2);
      accept = true;
      await tap(find.text('Try again'));
      expect(g.locked, isFalse);
      expect(attempts, 3);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await t.pumpAndSettle();
      expect(attempts, 3);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await t.pumpAndSettle();
      expect(attempts, 4);
      expect(g.locked, isFalse);
      accept = false;
      await tap(find.byType(Switch).first);
      expect(g.gate, Gate.biometric);
      expect(attempts, 5);
      accept = true;
      await tap(find.text('Try again'));
      expect(g.gate, Gate.off);
      expect(attempts, 6);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Conversion preserves the existing PIN and falls back only after a failed prompt',
    (t) async {
      int calls = 0;
      final g = await boot(
        t,
        empty: true,
        width: 380,
        prompt: (_, {required deviceCredential}) async => ++calls == 1,
      );
      await g.configure(Gate.pin, '3026');
      Future<void> tap(String title) async {
        await t.tap(find.text(title).last);
        await t.pumpAndSettle();
      }

      await tap('Settings');
      await tap('Change unlock method');
      await t.enterText(find.byType(EditableText).last, '3026');
      await tap('Continue');
      await tap('Windows Hello');
      await tap('Set up');
      expect(g.gate, Gate.biometric);
      expect(g.fallback, Gate.pin);
      g.lock();
      await t.pumpAndSettle();
      expect(calls, 2);
      expect(g.locked, isTrue);
      expect(find.byType(EditableText), findsOneWidget);
      expect(find.text('Unlock'), findsNothing);
      await t.enterText(find.byType(EditableText).last, '3026');
      await t.pumpAndSettle();
      expect(g.locked, isFalse);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Dock extends under the system inset and keeps targets clear at maximum scale',
    (t) async {
      final g = await boot(t, empty: true, width: 350);
      t.view.physicalSize = const Size(350, 600);
      t.view.padding = const FakeViewPadding(bottom: 32);
      t.view.viewPadding = const FakeViewPadding(bottom: 32);
      await g.set('floating', false);
      await g.set('followScale', false);
      await g.set('scale', 140);
      await g.set('glass', 1);
      await t.pumpAndSettle();
      expect(t.getBottomLeft(find.byType(NavigationBar)).dy, 600);
      expect(t.getBottomLeft(find.text('Settings')).dy, lessThan(568));
      await t.tap(find.text('Settings'));
      await t.pumpAndSettle();
      await t.tap(find.text('Theme'));
      await t.pumpAndSettle();
      expect(find.text('Live preview'), findsOneWidget);
      expect(
        t.widget<PrismApp>(find.byType(PrismApp)).liquidGlass,
        LiquidGlassQuality.standard,
      );
      await g.set('floating', true);
      await g.set('glass', 2);
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(t.getBottomLeft(find.byType(FloatingNavigationBar)).dy, 561);
      t.view.padding = const FakeViewPadding();
      t.view.viewPadding = const FakeViewPadding();
      await t.pumpAndSettle();
      expect(t.getBottomLeft(find.byType(FloatingNavigationBar)).dy, 585);
      t.view.systemGestureInsets = const FakeViewPadding(bottom: 26);
      await t.pumpAndSettle();
      expect(t.getBottomLeft(find.byType(FloatingNavigationBar)).dy, 566);
      await g.set('floating', false);
      await t.pumpAndSettle();
      expect(t.getBottomLeft(find.byType(NavigationBar)).dy, 600);
      final settingsTab = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      );
      expect(t.getBottomLeft(settingsTab).dy, lessThan(574));
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Favorite countdowns fit the default desktop and phone widths', (
    t,
  ) async {
    await boot(t, width: 921);
    for (final (width, visible) in [(921.0, 3), (390.0, 2), (350.0, 2)]) {
      t.view.physicalSize = Size(width, 640);
      await t.pumpAndSettle();
      final favorites = find.byWidgetPredicate(
        (w) => w is CodeLine && w.compact,
      );
      final last = t.getRect(favorites.at(visible - 1));
      final viewport = t.getRect(
        find
            .ancestor(
              of: favorites.first,
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      );
      expect(viewport.right - last.right, greaterThanOrEqualTo(12));
    }
    await t.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Floating dock responds to screen height, gesture and button insets',
    (t) async {
      await boot(t, empty: true, width: 390);
      for (final (height, inset, gesture, gap)
          in <(double, double, double, double)>[
            (850, 0, 0, 20),
            (850, 24, 16, 36),
            (850, 0, 24, 36),
            (850, 48, 24, 56),
            (420, 0, 0, 12),
            (420, 0, 18, 24),
          ]) {
        t.view.physicalSize = Size(390, height);
        t.view.padding = FakeViewPadding(bottom: inset);
        t.view.viewPadding = FakeViewPadding(bottom: inset);
        t.view.systemGestureInsets = FakeViewPadding(bottom: gesture);
        await t.pumpAndSettle();
        final dock = t.getRect(find.byType(FloatingNavigationBar));
        expect(dock.bottom, height - gap);
      }
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Seconds change directly and only the expiring code fades in place',
    (t) async {
      final g = await boot(t);
      final line = find.byType(CodeLine).first;
      Finder inside(Finder matching) =>
          find.descendant(of: line, matching: matching);
      final digits = inside(find.textContaining(RegExp(r'^\d{3} \d{3}$')));
      final now = t.binding.clock.now().millisecondsSinceEpoch;
      await t.pump(Duration(milliseconds: 28920 - now % 30000 + 30000));
      await t.pump(const Duration(milliseconds: 40));
      List<double> opacity() => t
          .widgetList<FadeTransition>(inside(find.byType(FadeTransition)))
          .map((w) => w.opacity.value)
          .toList();
      expect(opacity(), [1]);
      expect(inside(find.text('2')), findsOneWidget);
      await t.pump(const Duration(milliseconds: 42));
      expect(inside(find.text('2')), findsNothing);
      expect(inside(find.text('1')), findsOneWidget);
      await t.pump(const Duration(milliseconds: 918));
      expect(inside(find.text('1')), findsOneWidget);
      final expired = t.widget<Text>(digits).data!;
      final origin = t.getCenter(digits);
      final ring = t.getCenter(inside(find.text('1')));
      await t.pump(const Duration(milliseconds: 40));
      expect(opacity(), [closeTo(.5, .02)]);
      expect(t.getCenter(digits), origin);
      await t.pump(const Duration(milliseconds: 42));
      expect(find.text(expired), findsNothing);
      expect(inside(find.text('30')), findsOneWidget);
      expect(inside(find.text('1')), findsNothing);
      await t.pump(const Duration(milliseconds: 40));
      expect(opacity(), [closeTo(.5, .02)]);
      expect(t.getCenter(inside(find.text('30'))), ring);
      expect(inside(find.byType(FractionalTranslation)), findsNothing);
      expect(digits, findsOneWidget);
      await t.pump(const Duration(milliseconds: 40));
      expect(opacity(), [1]);
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await t.pump(const Duration(milliseconds: 838));
      await t.pump(const Duration(milliseconds: 40));
      expect(opacity(), everyElement(1));
      await g.configure(Gate.pin, '3026');
      g.lock();
      await t.pump();
      expect(
        find.textContaining(RegExp(r'^\d{3} \d{3}$'), skipOffstage: false),
        findsNothing,
      );
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Theme preview, swatches, pure black, navigation styles and large text',
    (t) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        Device.channel,
        (call) async => switch (call.method) {
          'wallpaper' => 0xff29898d,
          'fonts' => ['Test', 'Example'],
          _ => null,
        },
      );
      addTearDown(
        () => messenger.setMockMethodCallHandler(Device.channel, null),
      );
      final g = await boot(t, empty: true, width: 390);
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f.last);
        await t.pumpAndSettle();
        await t.tap(f.last);
        await t.pumpAndSettle();
      }

      await tap(find.text('Settings'));
      await tap(find.text('Theme'));
      expect(find.byType(ThemeSettings), findsOneWidget);
      expect(find.byType(NavigationDock), findsNothing);
      await tap(find.byKey(const ValueKey(('mode', 2))));
      await tap(find.byKey(const ValueKey(('black', 1))));
      expect(
        Theme.of(t.element(find.byType(ThemeSettings))).scaffoldBackgroundColor,
        const Color(0xff000000),
      );
      await g.set('mode', 1);
      await g.setColorSource('accentSource', 1);
      await t.pumpAndSettle();
      expect(g.prefs.getInt('wallpaper'), 0xff29898d);
      final theme = Theme.of(t.element(find.byType(ThemeSettings)));
      expect(
        theme.scaffoldBackgroundColor,
        isNot(theme.colorScheme.surfaceContainer),
      );
      Future<void> scrollTo(Finder f) async {
        await t.scrollUntilVisible(
          f,
          245,
          scrollable: find
              .descendant(
                of: find.byType(ThemeSettings),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await t.pumpAndSettle();
      }

      final dock = find.byKey(const ValueKey(('floating', 1)));
      await scrollTo(dock);
      await tap(dock);
      await tap(find.byKey(const ValueKey(('slide', 0))));
      final ultra = find.byKey(const ValueKey(('glass', 2)));
      await scrollTo(ultra);
      await tap(ultra);
      expect(
        t.widget<PrismApp>(find.byType(PrismApp)).liquidGlass,
        LiquidGlassQuality.ultra,
      );
      await g.set('filled', true);
      await g.set('blur', true);
      await g.set('scale', 140);
      await g.set('followScale', false);
      await t.pumpAndSettle();
      expect(t.widget<PrismApp>(find.byType(PrismApp)).textScale, 1.4);
      await scrollTo(find.byType(Slider));
      expect(find.text('140%'), findsWidgets);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      await g.set('locale', 'zh-CN');
      t.view.physicalSize = const Size(850, 610);
      await t.pumpAndSettle();
      expect(find.byType(NavigationSidebar), findsOneWidget);
      await tap(find.text('主题'));
      await g.set('locale', 'zh-TW');
      await t.pumpAndSettle();
      expect(find.byType(ThemeSettings), findsOneWidget);
      final scrollable = find
          .descendant(
            of: find.byType(ThemeSettings),
            matching: find.byType(Scrollable),
          )
          .first;
      await t.scrollUntilVisible(
        find.text('主題模式'),
        -310,
        scrollable: scrollable,
      );
      await t.pumpAndSettle();
      expect(find.text('主題模式'), findsOneWidget);
      await g.set('locale', 'en');
      await t.pumpAndSettle();
      await scrollTo(find.text('Color style'));
      await tap(find.text('Color style'));
      await tap(find.text('Mono'));
      expect(g.prefs.getInt('style'), 3);
      await tap(find.bySemanticsLabel('Custom color'));
      await t.enterText(find.byType(EditableText).last, '#FF0088');
      await tap(find.text('Save'));
      expect(g.prefs.getInt('accent'), 0xffff0088);
      expect(g.prefs.getStringList('palette'), contains(0xffff0088.toString()));
      await scrollTo(find.text('Default'));
      await tap(find.text('Default'));
      await tap(find.text('Test'));
      expect(g.prefs.getString('font'), 'Test');
      expect(
        Theme.of(t.element(find.byType(ThemeSettings))).fontFamily,
        'Test',
      );
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
