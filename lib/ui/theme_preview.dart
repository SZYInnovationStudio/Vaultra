part of '../main.dart';

class _Preview extends StatefulWidget {
  const _Preview({required this.prefs, required this.slide});
  final SharedPreferences prefs;
  final bool slide;
  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  int page = 0;
  @override
  void didUpdateWidget(_Preview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slide != widget.slide) page = (page + 1) % 4;
  }

  @override
  Widget build(BuildContext c) {
    final cs = c.colorScheme, s = c.l, p = widget.prefs;
    final floating = p.getBool('floating') ?? true,
        glass = p.getInt('glass') ?? 0;
    final modes = _modeNames(s), styles = _styleNames(s);
    final glyphs = [_shield, _backup, _options, _info];
    final labels = [s.codes, s.backup, s.settings, s.about];
    final background = Theme.of(c).scaffoldBackgroundColor;
    final controls = Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final (i, icon) in glyphs.indexed)
          Expanded(
            child: PressRegion(
              onTap: () => setState(() => page = i),
              child: Semantics(
                label: labels[i],
                selected: i == page,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 24,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: i == page
                        ? cs.primary.withValues(alpha: .15)
                        : const Color(0x00000000),
                  ),
                  child: Center(
                    child: GlyphIcon(
                      icon,
                      size: 13,
                      color: i == page ? cs.primary : cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    Widget sketch(int i) {
      final highlight = i == 0;
      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(8),
        decoration: ShapeDecoration(
          color: highlight ? cs.primary : SurfaceLevel.card.colorOf(cs),
          shape: AppShape.all(11),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GlyphIcon(
                  glyphs[(i + page) % 4],
                  size: 11,
                  color: highlight ? cs.onPrimary : cs.primary,
                ),
                const SizedBox(width: 4),
                Container(
                  width: i.isEven ? 34 : 46,
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: (highlight ? cs.onPrimary : cs.onSurfaceVariant)
                        .withValues(alpha: .45),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            if (page == 0 || i == 0)
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        (page + i).isEven ? s.demoCode : s.demoCodeAlt,
                        textScaler: TextScaler.noScaling,
                        style: AppTextStyle.headline
                            .of(c)
                            .copyWith(
                              fontSize: 13,
                              letterSpacing: .65,
                              color: highlight ? cs.onPrimary : cs.onSurface,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
                  ),
                  CustomPaint(
                    size: const Size.square(12),
                    painter: _Ring(
                      .72 - i * .1,
                      highlight ? cs.onPrimary : cs.primary,
                    ),
                  ),
                ],
              )
            else
              Container(
                width: 60,
                height: 4,
                color: cs.primary.withValues(alpha: .25),
              ),
          ],
        ),
      );
    }

    final screen = Semantics(
      label: s.themePreview,
      child: SizedBox(
        width: 120,
        height: 224,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: background,
            shape: AppShape.all(23),
            shadows: [
              BoxShadow(
                color: cs.onSurface.withValues(alpha: .12),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  top: 9,
                  left: 47,
                  right: 47,
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: cs.onSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                Positioned.fill(
                  top: 22,
                  left: 9,
                  right: 9,
                  child: _PageMotion(
                    slide: widget.slide,
                    index: page,
                    child: GestureDetector(
                      key: ValueKey(page),
                      onTap: () => setState(() => page = (page + 1) % 4),
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              labels[page],
                              textScaler: TextScaler.noScaling,
                              style: AppTextStyle.headline
                                  .of(c)
                                  .copyWith(fontSize: 12),
                            ),
                            const SizedBox(height: 6),
                            for (int i = 0; i < 4; i++) sketch(i),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: floating ? 8 : 0,
                  left: floating ? 8 : 0,
                  right: floating ? 8 : 0,
                  child: glass != 0 && floating
                      ? LiquidGlass(
                          style: LiquidGlassStyle.regular(cs),
                          child: Padding(
                            padding: const EdgeInsets.all(3),
                            child: controls,
                          ),
                        )
                      : Container(
                          padding: EdgeInsets.fromLTRB(
                            4,
                            4,
                            4,
                            floating ? 4 : 9,
                          ),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(
                              floating ? 18 : 0,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: cs.onSurface.withValues(alpha: .1),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: controls,
                        ),
                ),
                IgnorePointer(
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                      shape: AppShape.all(23).copyWith(
                        side: BorderSide(
                          color: cs.onSurface.withValues(alpha: .10),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Widget chip(Widget glyph, String label) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: ShapeDecoration(
        color: SurfaceLevel.card.colorOf(cs),
        shape: AppShape.full,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          glyph,
          const SizedBox(width: 7),
          Flexible(
            child: Text(
              label,
              style: AppTextStyle.footnote.of(c, emphasized: true),
            ),
          ),
        ],
      ),
    );
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          s.themePreview,
          style: AppTextStyle.title2.of(c, emphasized: true),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            chip(
              GlyphIcon(_sun, color: cs.primary, size: 16),
              modes[p.getInt('mode') ?? 0],
            ),
            chip(
              Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cs.primary,
                ),
              ),
              styles[p.getInt('style') ?? 0],
            ),
            chip(
              GlyphIcon(_layout, color: cs.primary, size: 16),
              floating ? s.floating : s.docked,
            ),
            chip(
              GlyphIcon(_glass, color: cs.primary, size: 16),
              '${s.glass} · ${_glassNames(s)[glass]}',
            ),
            chip(
              GlyphIcon(_type, color: cs.primary, size: 16),
              _percent(c, MediaQuery.textScalerOf(c).scale(1)),
            ),
          ],
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      child: LayoutBuilder(
        builder: (ctx, box) => box.maxWidth < 282
            ? Column(children: [screen, _gap, summary])
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  screen,
                  const SizedBox(width: 22),
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 340),
                      child: summary,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({
    required this.theme,
    this.split,
    required this.floating,
    required this.glass,
    this.animation,
    required this.black,
  });
  final ThemeData theme;
  final ThemeData? split;
  final bool floating, black;
  final int glass;
  final int? animation;
  @override
  Widget build(BuildContext c) => SizedBox(
    width: 44,
    height: 30,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: CustomPaint(painter: _ThumbPaint(this)),
    ),
  );
}

class _ThumbPaint extends CustomPainter {
  _ThumbPaint(this.thumb);
  final _Thumb thumb;
  @override
  void paint(Canvas canvas, Size size) {
    final brush = Paint();
    void pill(
      double x,
      double y,
      double w,
      double h,
      Color color, [
      double r = 3,
    ]) => canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      brush..color = color,
    );
    void screen(ThemeData t) {
      final cs = t.colorScheme;
      final base = thumb.black
          ? const Color(0xff000000)
          : t.scaffoldBackgroundColor;
      canvas.drawColor(base, BlendMode.srcOver);
      pill(0, 0, 44, 30, cs.primary.withValues(alpha: thumb.black ? 0 : .065));
      if (thumb.animation != null) {
        for (int i = 0; i < 3; i++) {
          final animation = thumb.animation == 0;
          final x = animation ? (i * 12.0 + 3) : (i * 5.0 + 7);
          pill(
            x,
            5,
            animation ? 13 : 20,
            20,
            cs.primary.withValues(alpha: .22 + i * .32),
            4,
          );
          pill(x + 3, 9, 7, 2, cs.onPrimary.withValues(alpha: .8));
        }
        return;
      }
      pill(4, -4, 36, 10, SurfaceLevel.card.colorOf(cs));
      pill(4, 8, 16, 8, cs.primary);
      pill(22, 8, 18, 8, cs.primary.withValues(alpha: .32));
      final floating = thumb.floating, glass = thumb.glass;
      if (glass != 0) {
        pill(6, 17, 17, 10, cs.primary.withValues(alpha: .68));
        pill(25, 18, 12, 9, cs.tertiary.withValues(alpha: .7));
      }
      pill(
        floating ? 4 : 0,
        18,
        floating ? 36 : 44,
        floating ? 9 : 12,
        SurfaceLevel.card.colorOf(cs).withValues(alpha: [1.0, .77, .51][glass]),
        floating ? 6 : 0,
      );
      if (glass > 0) {
        pill(
          8,
          18,
          28,
          1,
          cs.onPrimary.withValues(alpha: glass == 1 ? .52 : .86),
        );
      }
      for (int i = 0; i < 4; i++) {
        pill(
          8 + i * 8,
          21,
          3.4,
          3.4,
          i == 0 ? cs.primary : cs.onSurfaceVariant.withValues(alpha: .5),
        );
      }
    }

    screen(thumb.theme);
    if (thumb.split != null) {
      canvas.save();
      canvas.clipPath(
        Path()
          ..moveTo(28, 0)
          ..lineTo(44, 0)
          ..lineTo(44, 30)
          ..lineTo(16, 30)
          ..close(),
      );
      screen(thumb.split!);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ThumbPaint oldDelegate) => thumb != oldDelegate.thumb;
}
