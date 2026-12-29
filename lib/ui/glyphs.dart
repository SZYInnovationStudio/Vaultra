part of '../main.dart';

GlyphTone _tone(Glyph icon) {
  if (icon == _lock || icon == _shield || icon == _edit) {
    return GlyphTone.connection;
  }
  if (icon == _backup ||
      icon == _download ||
      icon == _clock ||
      icon == _refresh) {
    return GlyphTone.data;
  }
  if (icon == _palette || icon == _globe || icon == _type) {
    return GlyphTone.settings;
  }
  return GlyphTone.system;
}

// Prism draws these on a 24-unit grid with 1.8-unit round strokes.
// Solid details also become clean cutouts on selected destinations.
const _line = GlyphRole.line, _detail = GlyphRole.detail;

const _plus = Glyph([GlyphPath('M4 12H20 M12 4V20', role: _line)]);
const _shield = Glyph([
  GlyphPath(
    'M12 2.6 Q12.4 2.6 12.9 2.8 L19.9 5.35 Q20.6 5.6 20.6 6.4 C20.6 14 17.9 18.3 12.7 21.2 Q12 21.6 11.3 21.2 C6.1 18.3 3.4 14 3.4 6.4 Q3.4 5.6 4.1 5.35 L11.1 2.8 Q11.6 2.6 12 2.6 Z',
  ),
  GlyphPath('M8.45 11.65 L11.05 14.25 L15.8 9.15', role: _detail),
]);

const _backup = Glyph([
  GlyphPath(
    'M3.5 14.5V17.5Q3.5 20 6 20H18Q20.5 20 20.5 17.5V14.5',
    role: _line,
  ),
  GlyphPath('M12 14V3.7 M7.6 8L12 3.6L16.4 8', role: _line),
]);
const _download = Glyph([
  GlyphPath(
    'M3.5 14.5V17.5Q3.5 20 6 20H18Q20.5 20 20.5 17.5V14.5',
    role: _line,
  ),
  GlyphPath('M12 3.6V14.2 M7.6 9.9L12 14.3L16.4 9.9', role: _line),
]);

// Rails terminate at the rings, never crossing their hollow centers.
const _options = Glyph([
  GlyphPath('M3 7H5.45 M11.55 7H21 M3 17H12.45 M18.55 17H21', role: _line),
  GlyphCircle(8.5, 7, 2.95),
  GlyphCircle(15.5, 17, 2.95),
]);

const _info = Glyph([
  GlyphCircle(12, 12, 9.15),
  GlyphCircle(12, 7.85, 1.16, solid: true, role: _detail),
  GlyphPath('M11 11.45H12.1V16.65 M10.55 16.65H13.65', role: _detail),
]);
const _star = Glyph([
  GlyphPath(
    'M12 2.65 Q12.45 2.65 12.75 3.25 L15.15 8.3 L20.7 9.05 Q22 9.25 21.1 10.2 L17.05 14.1 L18.1 19.65 Q18.3 20.85 17.15 20.3 L12 17.65 L6.85 20.3 Q5.7 20.85 5.9 19.65 L6.95 14.1 L2.9 10.2 Q2 9.25 3.3 9.05 L8.85 8.3 L11.25 3.25 Q11.55 2.65 12 2.65Z',
  ),
]);
const _unlocked = Glyph([
  GlyphPath('M7.4 9.5V7.4A4.6 4.6 0 0 1 16.5 6.4', role: _line),
  GlyphBox(4.6, 9.5, 19.4, 21, 3),
  GlyphPath('M12 14.1V16.4', role: _detail),
]);
const _patternGlyph = Glyph([
  GlyphCircle(5, 5, 1.65, solid: true),
  GlyphCircle(5, 12, 1.65, solid: true),
  GlyphCircle(5, 19, 1.65, solid: true),
  GlyphCircle(12, 5, 1.65, solid: true),
  GlyphCircle(12, 12, 1.65, solid: true),
  GlyphCircle(12, 19, 1.65, solid: true),
  GlyphCircle(19, 5, 1.65, solid: true),
  GlyphCircle(19, 12, 1.65, solid: true),
  GlyphCircle(19, 19, 1.65, solid: true),
]);
const _lock = Glyph([
  GlyphPath('M7.4 9.5V7.4A4.6 4.6 0 0 1 16.6 7.4V9.5', role: _line),
  GlyphBox(4.6, 9.5, 19.4, 21, 3),
  GlyphPath('M12 14.1V16.4', role: _detail),
]);
const _globe = Glyph([
  GlyphCircle(12, 12, 9.1),
  GlyphOval(8.2, 3.25, 15.8, 20.75, role: _detail),
  GlyphPath('M3.3 12H20.7', role: _detail),
]);
const _palette = Glyph([
  GlyphPath(
    'M12.3 2.95C6.95 2.95 2.75 6.95 2.75 12.25C2.75 17.3 6.9 21 11.2 21C13.05 21 13.7 19.9 13.18 18.35C12.55 16.38 13.42 15.1 15.48 15.1H17.3C19.98 15.1 21.25 13.4 21.25 10.95C21.25 6.5 17 2.95 12.3 2.95Z',
  ),
  GlyphCircle(7.2, 12.35, 1.22, solid: true, role: _detail),
  GlyphCircle(10.0, 8.15, 1.22, solid: true, role: _detail),
  GlyphCircle(15.25, 8.25, 1.22, solid: true, role: _detail),
]);
const _sun = Glyph([
  GlyphCircle(12, 12, 4.2),
  GlyphPath(
    'M12 2.4V4.45 M12 19.55V21.6 M2.4 12H4.45 M19.55 12H21.6 M5.2 5.2L6.66 6.66 M17.34 17.34L18.8 18.8 M5.2 18.8L6.66 17.34 M17.34 6.66L18.8 5.2',
    role: _line,
  ),
]);
const _type = Glyph([
  GlyphPath('M4.1 7.4V4.3H19.9V7.4 M12 4.5V19.7 M8.9 19.7H15.1', role: _line),
]);
const _layout = Glyph([
  GlyphBox(2.85, 4.1, 21.15, 19.9, 3.6),
  GlyphPath('M9.25 4.5V19.5', role: _detail),
  GlyphPath('M5.9 8.4H6.25 M5.9 12H6.25', role: _detail),
]);
const _motion = Glyph([
  GlyphPath(
    'M5.1 5.25L11.85 12L5.1 18.75 M12.15 5.25L18.9 12L12.15 18.75',
    role: _line,
  ),
]);
const _glass = Glyph([
  GlyphPath('M6.5 16H6Q3 16 3 13V6Q3 3 6 3H13Q16 3 16 6V6.5', role: _line),
  GlyphBox(9.5, 9.5, 21, 21, 3.4),
]);
const _photo = Glyph([
  GlyphBox(2.9, 4, 21.1, 20, 3.6),
  GlyphPath(
    'M3.35 16.2L8.35 11.25Q9 10.6 9.65 11.25L13.35 15L15.35 13.05Q16 12.4 16.65 13.05L20.7 17.1',
    role: _detail,
  ),
  GlyphCircle(15.75, 8.5, 1.36, role: _detail, solid: true),
]);
const _refresh = Glyph([
  GlyphPath(
    'M19.75 8.1A8.6 8.6 0 1 0 20.35 14.1 M19.75 3.45V8.2H15',
    role: _line,
  ),
]);
const _clock = Glyph([
  GlyphCircle(12, 12, 9.1),
  GlyphPath('M12 6.9V12.25L15.85 14.45', role: _detail),
]);
const _edit = Glyph([
  GlyphPath(
    'M3.25 20.75L4.45 15.3L16.08 3.67Q17.4 2.35 18.72 3.67L20.33 5.28Q21.65 6.6 20.33 7.92L8.7 19.55Z',
  ),
  GlyphPath('M13.8 6.35L17.65 10.2', role: _detail),
]);
const _list = Glyph([
  GlyphCircle(4.25, 6, 1.17, solid: true, role: _line),
  GlyphCircle(4.25, 12, 1.17, solid: true, role: _line),
  GlyphCircle(4.25, 18, 1.17, solid: true, role: _line),
  GlyphPath('M9 6H20.5M9 12H20.5M9 18H20.5', role: _line),
]);
const _scan = Glyph([
  GlyphPath(
    'M3 8V5Q3 3 5 3H8 M16 3H19Q21 3 21 5V8 M21 16V19Q21 21 19 21H16 M8 21H5Q3 21 3 19V16',
    role: _line,
  ),
  GlyphBox(7, 7, 10, 10, .6),
  GlyphBox(14, 7, 17, 10, .6),
  GlyphBox(7, 14, 10, 17, .6),
  GlyphPath('M14 14H17V17 M14 17H14.05', role: _line),
]);
