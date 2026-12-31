part of '../main.dart';

List<String> _modeNames(Strings s) => [s.autoTheme, s.light, s.dark];
List<String> _styleNames(Strings s) => [
  s.vivid,
  s.tinted,
  s.soft,
  s.monochrome,
];

Widget _languageRow(BuildContext c, GlobalState g) {
  final s = c.l, p = g.prefs;
  final local = p.getString('locale') ?? '';
  final choices = [
    ('', s.system),
    for (final lang in languages)
      (lang.toLanguageTag(), lookupStrings(lang).languageName),
  ];
  void language() => showFormSheet<void>(
    context: c,
    builder: (ctx) => sheetBody(ctx, s.language, [
      for (final (key, name) in choices)
        row(
          name,
          onTap: () {
            Navigator.pop(ctx);
            c.attempt(() => g.set('locale', key));
          },
          trailing: _check(ctx, key == local),
        ),
    ]),
  );

  return row(
    s.language,
    icon: _globe,
    onTap: language,
    trailing: _value(
      c,
      choices.where((v) => v.$1 == local).firstOrNull?.$2 ?? s.system,
    ),
  );
}

Widget _settings(
  BuildContext c,
  GlobalState g,
  VoidCallback backups,
  VoidCallback about,
  VoidCallback theme,
) {
  final s = c.l, p = g.prefs, enabled = g.gate != Gate.off;
  Widget option(
    String title,
    Glyph icon,
    String key,
    bool value, {
    String? detail,
  }) => row(
    title,
    icon: icon,
    detail: detail,
    trailing: Switch(
      value: value,
      onChanged: (v) => c.attempt(() => g.set(key, v)),
    ),
  );
  final mode = _modeNames(s)[p.getInt('mode') ?? 0];
  final style = _styleNames(s)[p.getInt('style') ?? 0];
  return _pageList(
    key: const PageStorageKey('settings'),
    top: _pageTop(c),
    padding: EdgeInsets.only(bottom: _pageFoot(c, g)),
    children: [
      heading(c, s.appearance),
      group([
        row(
          s.theme,
          icon: _palette,
          onTap: theme,
          trailing: _value(c, '$mode · $style', swatch: c.colorScheme.primary),
        ),
        _languageRow(c, g),
      ]),
      heading(c, s.security),
      group([
        row(
          s.access,
          icon: _lock,
          detail: s.accessHelp,
          trailing: Switch(
            value: enabled,
            onChanged: (v) => openGate(c, g, disable: !v),
          ),
        ),
        if (enabled)
          row(
            s.change,
            icon: _edit,
            trailing: _value(c, switch (g.gate) {
              Gate.pin => s.pinCode,
              Gate.pattern => s.pattern,
              _ => _authLabel(s),
            }),
            onTap: () => openGate(c, g),
          )
        else
          row(
            _authLabel(s),
            icon: _shield,
            onTap: () => openGate(c, g, initial: Gate.biometric),
            trailing: _value(c, s.enable),
          ),
        if (Device.mobileSecurity)
          option(s.hide, Glyphs.eyeOff, 'hide', g.hidden, detail: s.hideHelp),
        option(
          s.clear,
          Glyphs.paste,
          'clear',
          g.clearClipboard,
          detail: s.clipboardNote,
        ),
      ]),
      heading(c, s.backup),
      group([
        row(
          s.lastBackup,
          detail: _backupStatus(c, g),
          icon: _clock,
          onTap: backups,
        ),
        row(
          s.auto,
          icon: _refresh,
          trailing: _value(c, [s.off, s.daily, s.changes][g.policy.index]),
          onTap: backups,
        ),
        row(
          s.backupNow,
          icon: _backup,
          onTap: g.busy ? null : () => _exportFile(c, g),
        ),
        row(
          s.exportFile,
          icon: Glyphs.copy,
          onTap: g.busy ? null : () => _exportFile(c, g, setup: true),
        ),
        row(
          s.importFile,
          icon: _download,
          onTap: g.busy ? null : () => _importFile(c, g),
        ),
      ]),
      if (DesktopScope.maybeOf(c) case final desktop?) ...[
        heading(c, s.desktopFeatures),
        _DesktopSettings(desktop),
      ],
      _gap,
      group([row(s.about, icon: _info, onTap: about)]),
    ],
  );
}

Widget _value(BuildContext c, String value, {Color? swatch}) => ConstrainedBox(
  constraints: BoxConstraints(
    maxWidth: math.min(230, MediaQuery.sizeOf(c).width * .38),
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (swatch != null) ...[
        DecoratedBox(
          decoration: BoxDecoration(color: swatch, shape: BoxShape.circle),
          child: const SizedBox.square(dimension: 14),
        ),
        const SizedBox(width: 7),
      ],
      Flexible(
        child: Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyle.subheadline
              .of(c)
              .copyWith(color: c.colorScheme.onSurfaceVariant),
        ),
      ),
      const SizedBox(width: 6),
      const GlyphIcon(Glyphs.chevronForward, size: 15),
    ],
  ),
);

Widget _check(BuildContext c, bool selected) => SizedBox.square(
  dimension: 22,
  child: selected
      ? GlyphIcon(Glyphs.check, color: c.colorScheme.primary)
      : null,
);

Widget _about(BuildContext c, GlobalState g) {
  final s = c.l;
  void url(String address) => c.attempt(() async {
    if (!await launchUrl(
      Uri.parse(address),
      mode: LaunchMode.externalApplication,
    )) {
      throw Issue.failed;
    }
  });
  void document(String title, String asset) => c.attempt(() async {
    final data = (await rootBundle.loadString(asset)).replaceAll('\r\n', '\n');
    if (!c.mounted) return;
    final paragraphs = data.split('\n\n');
    await showFormSheet<void>(
      context: c,
      builder: (ctx) => sheetBody(ctx, title, [
        SizedBox(
          height: MediaQuery.sizeOf(ctx).height * .55,
          child: ListView.builder(
            itemCount: paragraphs.length,
            itemBuilder: (c, i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: hint(c, paragraphs[i]),
            ),
          ),
        ),
      ]),
    );
  });
  return _pageList(
    key: const PageStorageKey('about'),
    top: _pageTop(c),
    padding: EdgeInsets.only(bottom: _pageFoot(c, g)),
    children: [
      _gap,
      Center(child: brand(c, 94)),
      _gap,
      Center(
        child: Text(
          s.name,
          style: AppTextStyle.largeTitle.of(c, emphasized: true),
        ),
      ),
      Center(child: hint(c, s.studio)),
      const SizedBox(height: 5),
      Center(child: hint(c, s.version(appVersion))),
      heading(c, s.updates),
      _updateSettings(c, g),
      _gap,
      group([
        row(s.source, icon: _globe, detail: s.repo, onTap: () => url(s.repo)),
        row(
          s.contributors,
          icon: _star,
          detail: s.contributorNames,
          trailing: const SizedBox.shrink(),
        ),
      ]),
      heading(c, s.openSource),
      group([
        row(
          s.license,
          icon: _list,
          onTap: () => document(s.license, 'LICENSE'),
        ),
        row(
          s.prism,
          icon: _palette,
          detail: s.prismUrl,
          onTap: () => url(s.prismUrl),
        ),
        row(
          s.notices,
          icon: _info,
          onTap: () => document(s.notices, 'THIRD_PARTY_NOTICES.txt'),
        ),
        row(
          s.allLicenses,
          icon: Glyphs.copy,
          onTap: () => c.attempt(() async {
            final licenses = await LicenseRegistry.licenses.toList();
            if (!c.mounted) return;
            await showFormSheet<void>(
              context: c,
              builder: (ctx) => sheetBody(ctx, s.allLicenses, [
                SizedBox(
                  height: MediaQuery.sizeOf(ctx).height * .6,
                  child: ListView.builder(
                    itemCount: licenses.length,
                    itemBuilder: (context, i) {
                      final entry = licenses[i];
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          heading(context, entry.packages.join(', ')),
                          hint(
                            context,
                            entry.paragraphs.map((p) => p.text).join('\n\n'),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ]),
            );
          }),
        ),
      ]),
    ],
  );
}
