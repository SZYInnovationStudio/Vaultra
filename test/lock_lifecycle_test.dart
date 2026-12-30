import 'dart:async';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultra/providers/global_state.dart';

import 'ui_test.dart' show boot;

Future<GlobalState> protectedApp(WidgetTester t) async {
  final state = await boot(t, empty: true, width: 390);
  await state.configure(Gate.pin, '2604');
  await t.pumpAndSettle();
  return state;
}

void leave(GlobalState state) {
  state.didChangeAppLifecycleState(AppLifecycleState.inactive);
  state.didChangeAppLifecycleState(AppLifecycleState.hidden);
  state.didChangeAppLifecycleState(AppLifecycleState.paused);
}

void resume(GlobalState state) {
  state.didChangeAppLifecycleState(AppLifecycleState.hidden);
  state.didChangeAppLifecycleState(AppLifecycleState.inactive);
  state.didChangeAppLifecycleState(AppLifecycleState.resumed);
}

void main() {
  testWidgets(
    'The import button protects the picker trip, then restores normal locking',
    (t) async {
      final state = await protectedApp(t);
      final pending = Completer<void>();
      var opened = false;
      const picker = MethodChannel('plugins.flutter.io/file_selector');
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(picker, (
        call,
      ) async {
        expect(call.method, 'openFile');
        opened = true;
        await pending.future;
        return null;
      });
      await t.tap(find.text('Backups').last);
      await t.pumpAndSettle();
      await t.tap(find.text('Import backup'));
      await t.pump();
      expect(opened, isTrue);
      leave(state);
      await t.pump(const Duration(seconds: 10));
      pending.complete();
      await t.pump();
      resume(state);
      await t.pumpAndSettle();
      expect(state.locked, isFalse);
      expect(find.text('Import backup').hitTestable(), findsOneWidget);
      leave(state);
      expect(state.locked, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Permission overlays do not lock the app; an ordinary background trip does',
    (t) async {
      final state = await protectedApp(t);
      state.didChangeAppLifecycleState(AppLifecycleState.inactive);
      expect(state.locked, isFalse);
      state.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(state.locked, isFalse);
      leave(state);
      expect(state.locked, isTrue);
      resume(state);
      expect(state.locked, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  for (final early in [true, false]) {
    testWidgets(
      'Picker result ${early ? "before" : "after"} resume keeps the current session only once',
      (t) async {
        final state = await protectedApp(t);
        final picked = Completer<String?>();
        final request = state.systemDialog(() => picked.future);
        leave(state);
        expect(state.foreground, isFalse);
        await t.pump(const Duration(seconds: 35));
        if (early) {
          picked.complete('backup');
          expect(await request, 'backup');
        }
        resume(state);
        expect(state.foreground, isTrue);
        expect(state.locked, isFalse);
        await t.pump(const Duration(seconds: 65));
        expect(state.locked, isFalse);
        leave(state);
        expect(state.locked, isTrue);
        if (!early) {
          picked.complete(null);
          expect(await request, isNull);
        }
        resume(state);
        expect(state.locked, isTrue);
        await t.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  testWidgets(
    'Picker time limit starts at the first hidden event and does not reset on pause',
    (t) async {
      final state = await protectedApp(t);
      final picked = Completer<void>();
      final request = state.systemDialog(() => picked.future);
      state.didChangeAppLifecycleState(AppLifecycleState.hidden);
      await t.pump(const Duration(seconds: 32));
      state.didChangeAppLifecycleState(AppLifecycleState.paused);
      expect(state.locked, isFalse);
      await t.pump(const Duration(seconds: 28));
      expect(state.locked, isTrue);
      picked.complete();
      await request;
      resume(state);
      expect(state.locked, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Cancel, failure and manual lock never leave the next trip exempt',
    (t) async {
      final state = await protectedApp(t);
      await state.systemDialog(() async => null);
      await expectLater(
        state.systemDialog<void>(() => throw StateError('denied')),
        throwsStateError,
      );
      leave(state);
      expect(state.locked, isTrue);
      resume(state);
      await state.verify('2604');
      final result = Completer<void>();
      final pending = state.systemDialog(() => result.future);
      leave(state);
      state.lock();
      result.complete();
      await pending;
      resume(state);
      expect(state.locked, isTrue);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
