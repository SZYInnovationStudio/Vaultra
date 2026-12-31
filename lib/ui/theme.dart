part of '../main.dart';

String _percent(BuildContext c, double value) =>
    NumberFormat.percentPattern(c.l.localeName).format(value);
List<String> _glassNames(Strings s) => [s.off, s.standard, s.ultra];

Widget _section(BuildContext c, Glyph glyph, String title, {Widget? action}) =>
    Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        8,
        action == null ? 23 : 14,
        6,
        action == null ? 10 : 4,
      ),
      child: Row(
        children: [
          GlyphIcon(glyph, size: 18, color: c.colorScheme.onSurfaceVariant),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              title,
              style: AppTextStyle.subheadline
                  .of(c, emphasized: true)
                  .copyWith(color: c.colorScheme.onSurfaceVariant),
            ),
          ),
          ?action,
        ],
      ),
    );

class ThemeSettings extends ConsumerWidget {
  const ThemeSettings({super.key, this.topInset = 0});
  final double topInset;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context, g = ref.watch(globalProvider), p = g.prefs, s = c.l;
    final themes = ref.watch(_themes);
    final scale = p.getInt('scale') ?? 100,
        follow = p.getBool('followScale') ?? true;
    final font = p.getString('font') ?? '';
    final glass = p.getInt('glass') ?? 0,
        mode = p.getInt('mode') ?? 0,
        black = p.getBool('black') ?? false;
    final floating = p.getBool('floating') ?? true,
        slide = p.getBool('slide') ?? false;
    void set(String key, Object value) => c.attempt(() => g.set(key, value));
    Widget toggle(
      String key,
      String label, {
      bool initial = false,
      Glyph? icon,
    }) => row(
      label,
      icon: icon,
      trailing: Switch(
        value: p.getBool(key) ?? initial,
        onChanged: (v) => set(key, v),
      ),
    );
    Widget choices(
      String key,
      List<String> labels,
      int value,
      Widget Function(int) preview,
      ValueChanged<int> onChanged,
    ) => group([
      for (final (i, label) in labels.indexed)
        Semantics(
          selected: value == i,
          button: true,
          child: PressRegion(
            key: ValueKey((key, i)),
            onTap: () => onChanged(i),
            child: ListRow(
              minVerticalPadding: 10,
              leading: ExcludeSemantics(child: preview(i)),
              title: Text(label),
              trailing: _check(c, i == value),
            ),
          ),
        ),
    ]);
    Widget thumb({
      ThemeData? theme,
      bool split = false,
      bool? dock,
      int? quality,
      int? animation,
      bool black = false,
    }) => _Thumb(
      theme: theme ?? Theme.of(c),
      split: split ? themes.dark : null,
      floating: dock ?? floating,
      glass: quality ?? glass,
      animation: animation,
      black: black,
    );
    final dark = ColorScheme.fromSeed(
      seedColor: Color(_color(p, 'accentSource')),
      style: ColorStyle.values[p.getInt('style') ?? 0],
      brightness: Brightness.dark,
    );
    final percent = _percent(
      c,
      follow ? MediaQuery.textScalerOf(c).scale(1) : scale / 100,
    );
    return _pageList(
      key: const PageStorageKey('theme'),
      top: topInset,
      padding: const EdgeInsets.only(top: 4, bottom: 46),
      children: [
        _Preview(prefs: p, slide: slide),
        _section(c, _sun, s.displayMode),
        choices(
          'mode',
          _modeNames(s),
          mode,
          (i) =>
              thumb(theme: i == 2 ? themes.dark : themes.light, split: i == 0),
          (i) => set('mode', i),
        ),
        _section(c, _glass, s.blackMode),
        choices(
          'black',
          [s.standard, s.black],
          black ? 1 : 0,
          (i) => thumb(
            theme: ThemeData(colorScheme: dark.toPureBlack(i == 1)),
            black: i == 1,
          ),
          (i) => set('black', i == 1),
        ),
        _Palette(state: g),
        _section(c, _photo, s.background),
        group([
          for (final (i, label) in [
            s.matchTheme,
            s.wallpaper,
            s.fromImage,
          ].indexed)
            row(
              label,
              icon: [_palette, _sun, _photo][i],
              trailing: _check(c, (p.getInt('backgroundSource') ?? 0) == i),
              onTap: () => _source(c, g, 'backgroundSource', i),
            ),
          if (g.followsWallpaper)
            row(
              s.refreshColor,
              icon: _refresh,
              onTap: () => _source(
                c,
                g,
                'backgroundSource',
                p.getInt('backgroundSource') == 1 ? 1 : -1,
              ),
            ),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 9, 10, 2),
          child: hint(
            c,
            g.wallpaperUnavailable ? s.wallpaperError : s.wallpaperHelp,
            error: g.wallpaperUnavailable,
          ),
        ),
        _section(c, _layout, s.navigation),
        choices(
          'floating',
          [s.floating, s.docked],
          floating ? 0 : 1,
          (i) => thumb(dock: i == 0),
          (i) => set('floating', i == 0),
        ),
        _section(c, _motion, s.animation),
        choices(
          'slide',
          [s.slide, s.fade],
          slide ? 0 : 1,
          (i) => thumb(animation: i),
          (i) => set('slide', i == 0),
        ),
        _section(c, _glass, s.glass),
        choices(
          'glass',
          _glassNames(s),
          glass,
          (i) => thumb(quality: i),
          (i) => set('glass', i),
        ),
        if (!Device.mobileSecurity) ...[
          _section(c, _layout, s.sidePanel),
          group([toggle('blur', s.blur, icon: _layout)]),
        ],
        _section(c, _list, s.listIcons),
        group([toggle('filled', s.filled, icon: _list)]),
        _section(c, _type, s.font),
        group([
          row(
            s.font,
            icon: _type,
            trailing: _value(c, font.isEmpty ? s.fontDefault : font),
            onTap: () => showFormSheet<void>(
              context: c,
              builder: (_) => _FontPicker(
                selected: font,
                onSelected: (v) => set('font', v),
              ),
            ),
          ),
        ]),
        _section(
          c,
          _type,
          s.scale,
          action: IconButton(
            tooltip: s.reset,
            icon: const GlyphIcon(_refresh, size: 18),
            onPressed: () => c.attempt(() async {
              await g.set('scale', 100);
              await g.set('followScale', true);
            }),
          ),
        ),
        group([
          toggle('followScale', s.system, initial: true),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(s.sample, style: AppTextStyle.body.of(c)),
                    ),
                    Text(
                      percent,
                      style: AppTextStyle.headline
                          .of(c)
                          .copyWith(color: c.colorScheme.primary),
                    ),
                  ],
                ),
                if (!follow) ...[
                  const SizedBox(height: 10),
                  Slider(
                    min: 80,
                    max: 140,
                    divisions: 12,
                    value: scale.toDouble(),
                    label: percent,
                    onChanged: (v) => set('scale', v.round()),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      hint(c, _percent(c, .8)),
                      hint(c, _percent(c, 1.4)),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ]),
      ],
    );
  }
}

class _FontPicker extends StatefulWidget {
  const _FontPicker({required this.selected, required this.onSelected});
  final String selected;
  final ValueChanged<String> onSelected;
  @override
  State<_FontPicker> createState() => _FontPickerState();
}

class _FontPickerState extends State<_FontPicker> {
  final search = TextEditingController();
  late final fonts = Device.fonts();
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final s = c.l;
    Widget item(String name) => PressRegion(
      onTap: () {
        Navigator.pop(c);
        widget.onSelected(name);
      },
      child: ListRow(
        title: Text(
          name.isEmpty ? s.fontDefault : name,
          style: AppTextStyle.body
              .of(c)
              .copyWith(fontFamily: name.isEmpty ? null : name),
        ),
        trailing: _check(c, widget.selected == name),
      ),
    );
    return sheetBody(c, s.font, [
      SearchField(
        controller: search,
        hintText: s.fontSearch,
        onChanged: (_) => setState(() {}),
      ),
      _gap,
      item(''),
      SizedBox(
        height: MediaQuery.sizeOf(c).height * .46,
        child: FutureBuilder<List<String>>(
          future: fonts,
          builder: (ctx, snapshot) {
            if (snapshot.hasError) {
              return Center(child: hint(c, s.error, error: true));
            }
            if (!snapshot.hasData) return Center(child: hint(c, s.working));
            final rows = snapshot.data!
                .where(
                  (v) => v.toLowerCase().contains(
                    search.text.trim().toLowerCase(),
                  ),
                )
                .toList();
            if (rows.isEmpty) return Center(child: hint(c, s.noFonts));
            return ListView.builder(
              itemCount: rows.length,
              itemBuilder: (_, i) => item(rows[i]),
            );
          },
        ),
      ),
    ]);
  }
}
