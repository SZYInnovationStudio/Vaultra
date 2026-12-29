import 'package:flutter/widgets.dart';
import 'package:prism_ui/icons/icons.dart';

/// The two wings of the V are also the sides of the shield.
/// All launchers and the About mark share this 100-unit drawing.
class VaultraMark extends CustomPainter {
  const VaultraMark({this.small = false});
  final bool small;
  static const tile =
      'M50 0 C72 0 83 0 91.5 8.5 C100 17 100 28 100 50 '
      'C100 72 100 83 91.5 91.5 C83 100 72 100 50 100 '
      'C28 100 17 100 8.5 91.5 C0 83 0 72 0 50 '
      'C0 28 0 17 8.5 8.5 C17 0 28 0 50 0 Z';
  static const shield =
      'M17.1 26.8 L31.3 20.55 Q33 19.8 33.25 21.65 '
      'C35.3 37.4 40.25 51.55 50 62.85 '
      'C59.75 51.55 64.7 37.4 66.75 21.65 Q67 19.8 68.7 20.55 '
      'L82.9 26.8 Q84.3 27.45 84.1 29.15 '
      'C81.8 52.7 70.2 72.35 51.3 84.4 Q50 85.3 48.7 84.4 '
      'C29.8 72.35 18.2 52.7 15.9 29.15 Q15.7 27.45 17.1 26.8 Z';
  static const wing =
      'M39.2 77.3 Q44.9 69 50 62.85 C59.75 51.55 64.7 37.4 66.75 21.65 '
      'Q67 19.8 68.7 20.55 L82.9 26.8 Q84.3 27.45 84.1 29.15 '
      'C81.8 52.7 70.2 72.35 51.3 84.4 Q50 85.3 48.7 84.4 '
      'Q43.6 81.1 39.2 77.3 Z';
  static const keyhole =
      'M46.8 33.3 C44.05 32.05 42.4 29.45 42.4 26.35 '
      'C42.4 22.15 45.8 18.75 50 18.75 '
      'C54.2 18.75 57.6 22.15 57.6 26.35 '
      'C57.6 29.45 55.95 32.05 53.2 33.3 L54.8 43 '
      'Q55.1 44.8 53.25 44.8 H46.75 Q44.9 44.8 45.2 43 Z';
  static const smallKey =
      'M46 34 C38 30 40 17.5 50 17.5 C60 17.5 62 30 54 34 L55.5 45 H44.5 Z';
  static const top = Color(0xff1769f6);
  static const bottom = Color(0xff102476);
  static const ice = Color(0xff65f0e2);
  static const white = Color(0xffffffff);
  static final _base = const GlyphPath(tile).path;
  static final _shield = const GlyphPath(shield).path;
  static final _wing = Path.combine(
    PathOperation.intersect,
    _shield,
    const GlyphPath(wing).path,
  );
  static final _lock = const GlyphPath(keyhole).path;
  static final _smallLock = const GlyphPath(smallKey).path;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 100);
    final gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [top, bottom],
    ).createShader(const Rect.fromLTWH(0, 0, 100, 100));
    canvas.drawPath(_base, Paint()..shader = gradient);
    final paint = Paint()..color = white;
    canvas.drawPath(_shield, paint);
    canvas.drawPath(_wing, paint..color = ice);
    canvas.drawPath(small ? _smallLock : _lock, paint..color = white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(VaultraMark oldDelegate) => small != oldDelegate.small;
}
