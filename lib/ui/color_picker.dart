part of '../main.dart';

String _hex(int color) =>
    '#${(color & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';

Future<void> _source(BuildContext c, GlobalState g, String key, int source) =>
    c.attempt(() async {
      if (source == -1) {
        await g.refreshWallpaper();
        return;
      }
      final color = source == 2
          ? await g.systemDialog(Device.imageColor)
          : null;
      if (source == 2 && color == null) return;
      await g.setColorSource(key, source, color: color);
    });

class _Palette extends StatelessWidget {
  const _Palette({required this.state});
  final GlobalState state;
  @override
  Widget build(BuildContext c) {
    final s = c.l, p = state.prefs, cs = c.colorScheme;
    final selected = p.getInt('accent') ?? _defaultColor;
    final custom = p
        .getStringList('palette')
        ?.map(int.tryParse)
        .whereType<int>();
    final colors = <int>{
      ...?custom,
      if (custom == null) ...accents,
      selected,
    }.toList();
    final source = p.getInt('accentSource') ?? 0;
    final style = p.getInt('style') ?? 0;
    void edit([int? previous]) {
      showFormSheet<void>(
        context: c,
        builder: (context) => _CustomColor(
          initial: previous ?? _color(p, 'accentSource'),
          canDelete: previous != null && colors.length > 1,
          save: (value) {
            final list = colors.toList();
            if (previous != null) list.remove(previous);
            if (value != null && !list.contains(value)) {
              list.insert(
                previous == null ? list.length : colors.indexOf(previous),
                value,
              );
            }
            final next =
                value ?? (list.contains(selected) ? selected : list.first);
            c.attempt(
              () => state.setPalette(
                colors: list,
                selected: next,
                useColor: value != null || source == 0,
              ),
            );
          },
        ),
      );
    }

    void styles() => showFormSheet<void>(
      context: c,
      builder: (context) => sheetBody(context, s.style, [
        for (final (i, title) in _styleNames(s).indexed)
          Builder(
            builder: (ctx) {
              final scheme = ColorScheme.fromSeed(
                seedColor: Color(_color(p, 'accentSource')),
                style: ColorStyle.values[i],
                brightness: cs.brightness,
              );
              return PressRegion(
                onTap: () {
                  Navigator.pop(context);
                  c.attempt(() => state.set('style', i));
                },
                child: ListRow(
                  leading: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final tone in [
                        scheme.primary,
                        scheme.secondary,
                        scheme.tertiary,
                      ])
                        Container(
                          width: 13,
                          height: 24,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            color: tone,
                            borderRadius: BorderRadius.circular(7),
                          ),
                        ),
                    ],
                  ),
                  title: Text(title),
                  trailing: _check(c, i == style),
                ),
              );
            },
          ),
      ]),
    );
    Widget dot(
      String label,
      VoidCallback onTap, {
      int? color,
      bool active = false,
      bool wallpaper = false,
    }) {
      final ink = color != null && Color(color).computeLuminance() > .45
          ? const Color(0xff191919)
          : const Color(0xffffffff);
      return Semantics(
        label: label,
        selected: active,
        button: true,
        child: PressRegion(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 46,
            height: 46,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: active ? cs.primary : const Color(0x00000000),
                width: 2,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: cs.onSurface.withValues(alpha: .09)),
                shape: BoxShape.circle,
                color: color == null ? cs.surfaceContainer : Color(color),
                gradient: wallpaper
                    ? SweepGradient(
                        colors: [
                          for (final i in [0, 4, 5, 6, 1, 2, 3, 0])
                            Color(accents[i]),
                        ],
                      )
                    : null,
              ),
              child: Center(
                child: wallpaper
                    ? Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: cs.surface,
                        ),
                        child: GlyphIcon(
                          active ? Glyphs.check : _photo,
                          size: 16,
                          color: cs.onSurface,
                        ),
                      )
                    : color == null
                    ? GlyphIcon(_plus, color: cs.primary, size: 22)
                    : active
                    ? GlyphIcon(Glyphs.check, color: ink, size: 22)
                    : null,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(
          c,
          _palette,
          s.accent,
          action: IconButton(
            tooltip: s.reset,
            icon: const GlyphIcon(_refresh, size: 18),
            onPressed: () => c.attempt(() async {
              if (await confirm(c, s.reset, s.resetColors)) {
                await state.setPalette(
                  colors: accents,
                  selected: _defaultColor,
                  reset: true,
                );
              }
            }),
          ),
        ),
        group([
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
            child: Wrap(
              spacing: 5,
              runSpacing: 5,
              children: [
                dot(
                  s.wallpaper,
                  () => _source(c, state, 'accentSource', 1),
                  wallpaper: true,
                  active: source == 1,
                ),
                for (final color in colors)
                  GestureDetector(
                    onSecondaryTap: () => edit(color),
                    onLongPress: () => edit(color),
                    child: dot(
                      _hex(color),
                      () => c.attempt(
                        () => state.setColorSource(
                          'accentSource',
                          0,
                          color: color,
                        ),
                      ),
                      color: color,
                      active: source == 0 && selected == color,
                    ),
                  ),
                dot(s.custom, () => edit()),
              ],
            ),
          ),
          row(
            s.style,
            trailing: _value(c, _styleNames(s)[style]),
            onTap: styles,
          ),
          row(
            s.wallpaper,
            icon: _photo,
            trailing: Switch(
              value: source == 1,
              onChanged: (v) => _source(c, state, 'accentSource', v ? 1 : 0),
            ),
          ),
          row(
            s.fromImage,
            icon: _palette,
            trailing: source == 2
                ? _value(
                    c,
                    _hex(_color(p, 'accentSource')),
                    swatch: Color(_color(p, 'accentSource')),
                  )
                : null,
            onTap: () => _source(c, state, 'accentSource', 2),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 0),
          child: hint(c, s.paletteHelp),
        ),
      ],
    );
  }
}

class _CustomColor extends StatefulWidget {
  const _CustomColor({
    required this.initial,
    required this.canDelete,
    required this.save,
  });
  final int initial;
  final bool canDelete;
  final ValueChanged<int?> save;
  @override
  State<_CustomColor> createState() => _CustomColorState();
}

class _CustomColorState extends State<_CustomColor> {
  late int value = widget.initial;
  late HSVColor hsv = HSVColor.fromColor(Color(value));
  late final code = TextEditingController(text: _hex(value));
  bool valid = true;
  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  void change(HSVColor next) => setState(() {
    // Preserve the chosen hue even on the black and white edges of the pad.
    hsv = next;
    value = next.toColor().toARGB32();
    valid = true;
    code.text = _hex(value);
  });
  @override
  Widget build(BuildContext c) {
    final cs = c.colorScheme, s = c.l;
    final color = Color(value);
    void save(int? next) {
      Navigator.pop(c);
      widget.save(next);
    }

    return sheetBody(c, s.custom, [
      Row(
        children: [
          Container(
            height: 58,
            width: 58,
            decoration: ShapeDecoration(color: color, shape: AppShape.all(17)),
          ),
          _space,
          Expanded(
            child: field(
              c,
              s.hexColor,
              code,
              changed: (text) {
                final raw = text.trim().replaceFirst(RegExp(r'^#'), '');
                setState(() {
                  valid = RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(raw);
                  if (valid) {
                    value = 0xff000000 | int.parse(raw, radix: 16);
                    hsv = HSVColor.fromColor(Color(value));
                  }
                });
              },
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: LayoutBuilder(
          builder: (context, box) {
            void pick(Offset pos) {
              final saturation = (pos.dx / box.maxWidth).clamp(0.0, 1.0);
              final brightness = (1 - pos.dy / 120).clamp(0.0, 1.0);
              change(hsv.withSaturation(saturation).withValue(brightness));
            }

            return GestureDetector(
              onPanDown: (d) => pick(d.localPosition),
              onPanUpdate: (d) => pick(d.localPosition),
              child: SizedBox(
                height: 120,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xffffffff),
                            hsv.withValue(1).withSaturation(1).toColor(),
                          ],
                        ),
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0xff000000)],
                        ),
                      ),
                    ),
                    Positioned(
                      left: (box.maxWidth * hsv.saturation - 8).clamp(
                        0.0,
                        box.maxWidth - 16,
                      ),
                      top: ((1 - hsv.value) * 120 - 8).clamp(0.0, 104.0),
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xffffffff),
                            width: 2,
                          ),
                          boxShadow: const [
                            BoxShadow(blurRadius: 3, color: Color(0x66000000)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 8),
      LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth - 22;
          void pick(double x) =>
              change(hsv.withHue(((x - 11) / width).clamp(0.0, 1.0) * 360));
          return Semantics(
            label: s.hue,
            value: c.numText(hsv.hue.round()),
            increasedValue: c.numText(((hsv.hue + 5) % 360).round()),
            decreasedValue: c.numText(((hsv.hue + 355) % 360).round()),
            onIncrease: () => change(hsv.withHue((hsv.hue + 5) % 360)),
            onDecrease: () => change(hsv.withHue((hsv.hue + 355) % 360)),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => pick(d.localPosition.dx),
              onHorizontalDragUpdate: (d) => pick(d.localPosition.dx),
              child: SizedBox(
                height: 36,
                child: Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      height: 14,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          colors: [
                            for (int i = 0; i <= 6; i++)
                              HSVColor.fromAHSV(1, i * 60.0, 1, 1).toColor(),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: width * hsv.hue / 360,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hsv.withSaturation(1).withValue(1).toColor(),
                          border: Border.all(
                            color: const Color(0xffffffff),
                            width: 3,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x40000000), blurRadius: 4),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      for (final (label, shift) in [
        (s.redChannel, 16),
        (s.greenChannel, 8),
        (s.blueChannel, 0),
      ])
        Row(
          children: [
            SizedBox(
              width: 55,
              child: Text(label, style: AppTextStyle.callout.of(c)),
            ),
            Expanded(
              child: Slider(
                min: 0,
                max: 255,
                divisions: 255,
                value: ((value >> shift) & 255).toDouble(),
                onChanged: (v) => change(
                  HSVColor.fromColor(
                    Color((value & ~(255 << shift)) | (v.round() << shift)),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 46,
              child: Text(
                c.numText((value >> shift) & 255),
                textAlign: TextAlign.end,
                style: AppTextStyle.callout
                    .of(c)
                    .copyWith(color: cs.onSurfaceVariant),
              ),
            ),
          ],
        ),
      _gap,
      FilledButton(
        onPressed: valid ? () => save(value) : null,
        child: Text(s.save),
      ),
      if (widget.canDelete)
        TextButton(
          onPressed: () => save(null),
          child: Text(s.delete, style: TextStyle(color: cs.error)),
        ),
    ]);
  }
}
