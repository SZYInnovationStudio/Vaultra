part of '../main.dart';

class _SetupWizard extends StatefulWidget {
  const _SetupWizard({required this.state});
  final GlobalState state;
  @override
  State<_SetupWizard> createState() => _SetupWizardState();
}

class _SetupWizardState extends State<_SetupWizard> {
  bool moving = false;
  Future<void> go(int step) async {
    if (moving) return;
    moving = true;
    FocusScope.of(context).unfocus();
    try {
      await context.attempt(() => widget.state.advanceSetup(step));
    } finally {
      moving = false;
    }
  }

  @override
  Widget build(BuildContext c) {
    final s = c.l, g = widget.state, cs = c.colorScheme;
    final step = g.setupStep;
    final titles = [s.setupTheme, s.protect, s.setupPreferences, s.empty];
    final subtitles = [
      s.setupThemeHelp,
      s.setupSecurityHelp,
      s.setupPreferencesHelp,
      s.setupAccountHelp,
    ];
    final last = step == GlobalState.setupComplete - 1;
    final mobile = ViewScope.isMobileOf(c);
    final reduced = MediaQuery.disableAnimationsOf(c);
    final page = switch (step) {
      0 => _appearance(c, g),
      1 => _protection(c, g),
      2 => _preferences(c, g),
      _ => _accounts(c, g),
    };
    final skip = TextButton(
      key: const ValueKey('skipSetup'),
      onPressed: () => go(GlobalState.setupComplete),
      child: Text(last ? s.skip : s.skipAll),
    );
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && step > 0) go(step - 1);
      },
      child: Surface(
        color: Theme.of(c).scaffoldBackgroundColor,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 688, maxHeight: 900),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  mobile ? 18 : 28,
                  mobile ? 4 : 16,
                  mobile ? 18 : 28,
                  12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.setupStep(c.numText(step + 1)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.subheadline
                                .of(c, emphasized: true)
                                .copyWith(color: cs.primary),
                          ),
                        ),
                        skip,
                      ],
                    ),
                    Row(
                      children: [
                        for (int i = 0; i < 4; i++) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Expanded(
                            child: AnimatedContainer(
                              duration: Duration(
                                milliseconds: reduced ? 0 : 220,
                              ),
                              height: 4,
                              decoration: BoxDecoration(
                                color: i <= step
                                    ? cs.primary
                                    : cs.primary.withValues(alpha: .13),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: Duration(milliseconds: reduced ? 0 : 230),
                        switchInCurve: Curves.easeOutCubic,
                        transitionBuilder: (child, a) => FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(.04, 0),
                              end: Offset.zero,
                            ).animate(a),
                            child: child,
                          ),
                        ),
                        child: ListView(
                          key: ValueKey(step),
                          padding: const EdgeInsets.only(top: 22, bottom: 18),
                          children: [
                            Text(
                              titles[step],
                              style: AppTextStyle.title1.of(
                                c,
                                emphasized: true,
                              ),
                            ),
                            const SizedBox(height: 6),
                            hint(c, subtitles[step]),
                            const SizedBox(height: 20),
                            ...page,
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (step > 0)
                          IconButton(
                            tooltip: s.back,
                            onPressed: () => go(step - 1),
                            icon: const RotatedBox(
                              quarterTurns: 2,
                              child: GlyphIcon(Glyphs.chevronForward),
                            ),
                          ),
                        if (!last)
                          Expanded(
                            child: TextButton(
                              key: const ValueKey('skipStep'),
                              onPressed: () => go(step + 1),
                              child: Text(s.skipStep),
                            ),
                          ),
                        if (!last) _space,
                        Expanded(
                          child: FilledButton(
                            key: const ValueKey('setupNext'),
                            onPressed: () => go(step + 1),
                            child: Text(last ? s.finishSetup : s.next),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _appearance(BuildContext c, GlobalState g) {
    final p = g.prefs, s = c.l;
    Widget options(String key, List<String> names) => SegmentedControl<int>(
      value: p.getInt(key) ?? 0,
      segments: [for (final (i, name) in names.indexed) (i, name)],
      onChanged: (i) => c.attempt(() => g.set(key, i)),
    );
    return [
      _Preview(prefs: p, slide: p.getBool('slide') ?? false),
      _section(c, _sun, s.displayMode),
      options('mode', _modeNames(s)),
      _Palette(state: g),
      _section(c, _glass, s.glass),
      options('glass', _glassNames(s)),
      _gap,
      group([
        row(
          s.moreTheme,
          icon: _palette,
          onTap: () => showFormSheet<void>(
            context: c,
            props: const SheetProps(detents: [.95]),
            builder: (ctx) => SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ctx.l.theme,
                            style: AppTextStyle.title2.of(
                              ctx,
                              emphasized: true,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const GlyphIcon(Glyphs.close),
                          tooltip: ctx.l.close,
                        ),
                      ],
                    ),
                    const Expanded(child: ThemeSettings()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ]),
    ];
  }

  List<Widget> _protection(BuildContext c, GlobalState g) {
    final s = c.l;
    return [
      group([
        for (final (mode, name, icon) in [
          (Gate.pin, s.pinCode, _lock),
          if (Device.mobileSecurity) (Gate.pattern, s.pattern, _patternGlyph),
          (Gate.biometric, _authLabel(s), _shield),
        ])
          row(
            name,
            icon: icon,
            trailing: _check(c, g.gate == mode),
            onTap: () => openGate(c, g, initial: mode),
          ),
        row(
          s.noLock,
          icon: _unlocked,
          trailing: _check(c, g.gate == Gate.off),
          onTap: () =>
              g.gate == Gate.off ? go(2) : openGate(c, g, disable: true),
        ),
      ]),
      _gap,
      hint(c, g.gate == Gate.biometric ? s.bioStandalone : s.setupLockHelp),
    ];
  }

  List<Widget> _preferences(BuildContext c, GlobalState g) {
    final s = c.l;
    Widget toggle(String title, Glyph icon, String key, bool value) => row(
      title,
      icon: icon,
      trailing: Switch(
        value: value,
        onChanged: (v) => c.attempt(() => g.set(key, v)),
      ),
    );
    return [
      _updateSettings(c, g, setup: true),
      heading(c, s.security),
      group([
        if (Device.mobileSecurity)
          toggle(s.hide, Glyphs.eyeOff, 'hide', g.hidden),
        toggle(s.clear, Glyphs.paste, 'clear', g.clearClipboard),
        _languageRow(c, g),
      ]),
      heading(c, s.auto),
      _backupPolicies(c, g),
      _gap,
      hint(c, s.autoHelp),
    ];
  }

  List<Widget> _accounts(BuildContext c, GlobalState g) {
    final s = c.l;
    void add({bool manual = false, bool image = false}) => showFormSheet<void>(
      context: c,
      props: const SheetProps(detents: [.96]),
      builder: (_) => Editor(enterKey: manual, chooseImage: image),
    );
    return [
      group([
        if (Device.camera) row(s.scan, icon: _scan, onTap: () => add()),
        row(s.photo, icon: _photo, onTap: () => add(image: true)),
        row(s.manual, icon: _edit, onTap: () => add(manual: true)),
      ]),
      _gap,
      group([
        row(
          s.restoreSetup,
          icon: _download,
          detail: s.setupRestoreHelp,
          onTap: () => _importFile(c, g),
        ),
      ]),
    ];
  }
}
