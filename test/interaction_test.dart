import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaultra/main.dart';
import 'package:vaultra/providers/global_state.dart';

import 'ui_test.dart' show boot;

void main() {
  testWidgets(
    'Full sensor rectangle and finder stay aligned through rotations',
    (t) async {
      const preview = ValueKey('sensorImage');
      for (final size in [
        const Size(310, 406),
        const Size(490, 180),
        const Size(250, 250),
      ]) {
        for (final ratio in [9 / 16, 16 / 9, 3 / 4, 4 / 3, 1.0]) {
          await t.pumpWidget(
            Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: SizedBox.fromSize(
                  size: size,
                  child: ScanViewport(
                    aspectRatio: ratio,
                    preview: const ColoredBox(
                      key: preview,
                      color: Color(0xffffffff),
                    ),
                  ),
                ),
              ),
            ),
          );
          final box = t.getRect(find.byType(ScanViewport));
          final image = t.getRect(find.byKey(preview));
          final mask = t.getRect(find.byKey(const ValueKey('scanMask')));
          expect(image, mask);
          expect(image.center, box.center);
          expect(image.width / image.height, closeTo(ratio, 1e-6));
          expect(image.width, lessThanOrEqualTo(box.width + .001));
          expect(image.height, lessThanOrEqualTo(box.height + .001));
          final frame = ScanViewport.finder(mask.size).shift(mask.topLeft);
          expect(frame.center.dx, closeTo(image.center.dx, .001));
          expect(frame.center.dy, closeTo(image.center.dy, .001));
          expect(frame.width, closeTo(frame.height, .001));
          expect(
            mask.contains(frame.topLeft) && mask.contains(frame.bottomRight),
            isTrue,
          );
        }
      }
    },
  );

  testWidgets(
    'PIN unlock waits for the last digit, clears errors and keeps focus',
    (t) async {
      final state = await boot(t, empty: true, width: 360);
      await state.configure(Gate.pin, '001263');
      state.lock();
      await t.pumpAndSettle();
      final field = find.byType(EditableText);
      expect(find.text('Unlock'), findsNothing);
      expect(find.text('Reset'), findsNothing);
      await t.enterText(field, '00126');
      await t.pumpAndSettle();
      expect(state.locked, isTrue);
      expect(state.prefs.getInt('failures'), 0);
      await t.enterText(field, '001269');
      await t.pumpAndSettle();
      expect(state.locked, isTrue);
      expect(state.prefs.getInt('failures'), 1);
      expect(t.widget<EditableText>(field).controller.text, isEmpty);
      expect(t.widget<EditableText>(field).focusNode.hasFocus, isTrue);
      expect(find.text('Incorrect code. Try again.'), findsOneWidget);
      await t.enterText(field, '0');
      await t.pump();
      expect(find.text('Incorrect code. Try again.'), findsNothing);
      await t.enterText(field, '001263');
      await t.pumpAndSettle();
      expect(state.locked, isFalse);
      expect(find.byType(LockView), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'Pattern verifies on release only. Canceled strokes do not count',
    (t) async {
      final state = await boot(t, empty: true, width: 360);
      await state.configure(Gate.pattern, '03678');
      state.lock();
      await t.pumpAndSettle();
      final grid = find.byKey(const ValueKey('patternGrid'));
      expect(find.text('Unlock'), findsNothing);
      expect(find.text('Reset'), findsNothing);
      Future<TestGesture> stroke(List<int> indices) async {
        final rect = t.getRect(grid);
        Offset point(int i) =>
            rect.topLeft +
            Offset(
              (i % 3 + .5) * rect.width / 3,
              (i ~/ 3 + .5) * rect.height / 3,
            );
        final gesture = await t.startGesture(point(indices.first));
        for (final i in indices.skip(1)) {
          await gesture.moveTo(point(i));
          await t.pump();
        }
        return gesture;
      }

      final interrupted = await stroke([0, 3, 6, 7, 8]);
      expect(state.locked, isTrue);
      await interrupted.cancel();
      await t.pumpAndSettle();
      expect(state.prefs.getInt('failures'), 0);
      await (await stroke([0, 1, 2, 5])).up();
      await t.pumpAndSettle();
      expect(state.locked, isTrue);
      expect(state.prefs.getInt('failures'), 1);
      expect(find.text('Incorrect code. Try again.'), findsOneWidget);
      // Large jumps pass across 3 and 7, even without intermediate events.
      final valid = await stroke([0, 6, 8]);
      expect(state.locked, isTrue);
      await valid.up();
      await t.pumpAndSettle();
      expect(state.locked, isFalse);
      expect(state.prefs.getInt('failures'), 0);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
