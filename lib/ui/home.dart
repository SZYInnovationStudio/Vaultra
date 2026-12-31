part of '../main.dart';

double _pageTop(BuildContext c) =>
    (ViewScope.isMobileOf(c) ? MediaQuery.paddingOf(c).top + 10 : 16) + 54 + 8;

// Reserve the title for keyboard focus and ensureVisible without painting
// an opaque header. The actual title stays above page transitions.
class _BarClearance extends SliverPersistentHeaderDelegate {
  const _BarClearance(this.height);
  final double height;
  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;
  @override
  bool shouldRebuild(_BarClearance oldDelegate) => height != oldDelegate.height;
  @override
  Widget build(BuildContext context, double offset, bool overlapsContent) =>
      const SizedBox.expand();
}

Widget _pageList({
  required Key key,
  required double top,
  required EdgeInsets padding,
  required List<Widget> children,
}) => CustomScrollView(
  key: key,
  slivers: [
    if (top > 0)
      SliverPersistentHeader(pinned: true, delegate: _BarClearance(top)),
    SliverPadding(
      padding: padding,
      sliver: SliverList.list(children: children),
    ),
  ],
);

// The page scrolls under the title. A short gradient over the content (never
// over the title or buttons) leaves the first row fully clear at rest.
class _PageBar extends StatelessWidget {
  const _PageBar({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext c) {
    final height = _pageTop(c);
    final base = Theme.of(c).scaffoldBackgroundColor;
    final strong = MediaQuery.highContrastOf(c);
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: DecoratedBox(
              key: const ValueKey('pageShade'),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [
                    0,
                    1 - 29 / height,
                    1 - 19 / height,
                    1 - 9 / height,
                    1,
                  ],
                  colors: [
                    base.withValues(alpha: .99),
                    base.withValues(alpha: strong ? .99 : .96),
                    base.withValues(alpha: strong ? .96 : .85),
                    base.withValues(alpha: strong ? .65 : .38),
                    base.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 8,
            child: Listener(behavior: HitTestBehavior.opaque, child: child),
          ),
        ],
      ),
    );
  }
}

double _bottomSafe(BuildContext c) => math.max(
  MediaQuery.viewPaddingOf(c).bottom,
  MediaQuery.systemGestureInsetsOf(c).bottom,
);

double _dockGap(BuildContext c) => math.max(10, _bottomSafe(c) + 4);

double _pageFoot(BuildContext c, GlobalState state) {
  if (!ViewScope.isMobileOf(c)) return 32;
  final floating = state.prefs.getBool('floating') ?? true;
  return 14 +
      (floating
          ? NavigationDock.heightOf(c) + _dockGap(c)
          : 80 + _bottomSafe(c));
}

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  int tab = 0;
  bool themeOpen = false;
  bool expanded = true;
  final search = TextEditingController();
  bool hasSystemBackdrop = false;
  int backdropRevision = 0;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      globalProvider.select((g) => g.prefs.getBool('blur') ?? false),
      (previous, enabled) async {
        if (previous == null && !enabled) return;
        final revision = ++backdropRevision;
        final applied = await Device.sidebarBackdrop(enabled);
        if (mounted &&
            revision == backdropRevision &&
            applied != hasSystemBackdrop) {
          setState(() => hasSystemBackdrop = applied);
        }
      },
      fireImmediately: true,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final theme = Theme.of(context);
    unawaited(
      Device.caption(
        theme.scaffoldBackgroundColor.toARGB32(),
        theme.brightness == Brightness.dark,
      ),
    );
  }

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = ref.watch(globalProvider),
        s = context.l,
        cs = context.colorScheme;
    if (g.setupStep == GlobalState.welcomeStep) {
      return _WelcomePage(state: g);
    }
    if (g.setupStep < GlobalState.setupComplete) {
      return _SetupWizard(state: g);
    }
    final mobile = ViewScope.isMobileOf(context);
    final wide = ViewScope.sizeOf(context).width >= 890;
    final pages = [
      (_shield, s.codes),
      (_backup, s.backup),
      (_options, s.settings),
      (_info, s.about),
    ];

    final p = g.prefs;
    final floating = p.getBool('floating') ?? true,
        slide = p.getBool('slide') ?? false;
    void go(int i, {bool theme = false}) {
      FocusScope.of(context).unfocus();
      setState(() {
        tab = i;
        themeOpen = theme;
        search.clear();
      });
    }

    void add() => showFormSheet<void>(
      context: context,
      props: const SheetProps(detents: [.96]),
      builder: (_) => const Editor(),
    );
    final sidebar = wide && expanded;
    final blurred = p.getBool('blur') ?? false;
    final mica = blurred && !mobile && hasSystemBackdrop;
    final background = Theme.of(context).scaffoldBackgroundColor;
    final showBar = mobile && !themeOpen;
    // The Prism dock already includes an internal bottom margin. Substitute
    // the desired clearance instead of stacking it on a second SafeArea.
    final dockMargin =
        NavigationDock.insetOf(context) - NavigationDock.heightOf(context);
    final current = themeOpen ? s.theme : pages[tab].$2;
    final body = themeOpen
        ? ThemeSettings(topInset: _pageTop(context))
        : switch (tab) {
            0 => _dashboard(g, add, mobile),
            1 => _backups(context, g),
            2 => _settings(
              context,
              g,
              () => go(1),
              () => go(3),
              () => go(2, theme: true),
            ),
            _ => _about(context, g),
          };
    return PopScope(
      canPop: !themeOpen,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && themeOpen) go(2);
      },
      child: Surface(
        color: mica ? const Color(0x00000000) : background,
        child: SafeArea(
          top: !mobile,
          bottom: !showBar,
          child: Row(
            children: [
              if (!mobile)
                _SidePanel(
                  blurred: blurred,
                  mica: mica,
                  child: NavigationSidebar(
                    destinations: [
                      for (final (icon, label) in pages)
                        SidebarDestination(glyph: icon, label: label),
                    ],
                    selectedIndex: tab,
                    expanded: sidebar,
                    onSelected: go,
                    onToggle: wide
                        ? () => setState(() => expanded = !expanded)
                        : null,
                  ),
                ),
              Expanded(
                child: Stack(
                  children: [
                    if (mica)
                      Positioned.fill(child: ColoredBox(color: background)),
                    Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: tab == 0 ? 1440 : 868,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: mobile ? 16 : 28,
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              _pageMotion(
                                slide &&
                                    !MediaQuery.disableAnimationsOf(context),
                                KeyedSubtree(
                                  key: ValueKey((tab, themeOpen)),
                                  child: body,
                                ),
                              ),
                              Positioned(
                                top: 0,
                                left: 0,
                                right: 0,
                                child: _PageBar(
                                  child: SizedBox(
                                    height: 54,
                                    child: TonalButtonTheme(
                                      glass: LiquidGlassScope.of(context),
                                      child: Row(
                                        children: [
                                          if (themeOpen)
                                            IconButton(
                                              tooltip: s.back,
                                              onPressed: () => go(2),
                                              icon: const GlyphIcon(
                                                Glyphs.chevronBack,
                                              ),
                                            ),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsetsDirectional.only(
                                                    start: 4,
                                                  ),
                                              child: Text(
                                                current,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    (mobile
                                                            ? AppTextStyle
                                                                  .pageTitle
                                                            : AppTextStyle
                                                                  .title1)
                                                        .of(
                                                          context,
                                                          emphasized: true,
                                                        ),
                                              ),
                                            ),
                                          ),
                                          if (g.gate != Gate.off)
                                            IconButton(
                                              onPressed: g.lock,
                                              icon: const GlyphIcon(_lock),
                                              tooltip: s.lock,
                                            ),
                                          if (tab == 0 && g.items.isNotEmpty)
                                            Padding(
                                              padding:
                                                  const EdgeInsetsDirectional.only(
                                                    start: 6,
                                                  ),
                                              child: FilledButton.icon(
                                                onPressed: add,
                                                icon: const GlyphIcon(
                                                  _plus,
                                                  size: 19,
                                                ),
                                                label: Text(s.add),
                                              ),
                                            ),
                                        ],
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
                    if (showBar)
                      Positioned(
                        bottom: floating ? _dockGap(context) - dockMargin : 0,
                        left: 0,
                        right: 0,
                        child: floating
                            ? Center(
                                child: NavigationDock(
                                  destinations: [
                                    for (final (icon, label) in pages)
                                      NavigationDockDestination(
                                        glyph: icon,
                                        label: label,
                                      ),
                                  ],
                                  selectedIndex: tab,
                                  onSelected: go,
                                ),
                              )
                            : Builder(
                                builder: (c) => MediaQuery(
                                  data: MediaQuery.of(c).copyWith(
                                    padding: MediaQuery.paddingOf(c)
                                        .copyWith(bottom: _bottomSafe(context)),
                                  ),
                                  child: NavigationBar(
                                    destinations: [
                                      for (final (icon, label) in pages)
                                        NavigationDestination(
                                          icon: GlyphIcon(icon),
                                          label: label,
                                        ),
                                    ],
                                    selectedIndex: tab,
                                    onDestinationSelected: go,
                                  ),
                                ),
                              ),
                      ),
                    if (g.nudge)
                      Positioned(
                        bottom: showBar ? _pageFoot(context, g) : 22,
                        left: 14,
                        right: 14,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: Surface(
                              elevation: 10,
                              shape: AppShape.all(26),
                              color: cs.surfaceContainerLowest,
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      s.protect,
                                      style: AppTextStyle.headline.of(context),
                                    ),
                                    const SizedBox(height: 6),
                                    hint(context, s.protectHelp),
                                    const SizedBox(height: 10),
                                    Wrap(
                                      alignment: WrapAlignment.end,
                                      spacing: 10,
                                      runSpacing: 6,
                                      children: [
                                        TextButton(
                                          onPressed: g.skip,
                                          child: Text(s.skip),
                                        ),
                                        FilledButton(
                                          onPressed: () {
                                            g.skip();
                                            openGate(context, g);
                                          },
                                          child: Text(s.enable),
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
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dashboard(GlobalState g, VoidCallback add, bool mobile) {
    final c = context, s = c.l, cs = c.colorScheme;
    if (g.items.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            top: _pageTop(c),
            bottom: mobile ? _pageFoot(c, g) : 40,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              children: [
                const _EmptyCards(),
                _gap,
                Text(
                  s.empty,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.title1.of(c, emphasized: true),
                ),
                _gap,
                Text(
                  s.emptyHelp,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.callout
                      .of(c)
                      .copyWith(color: cs.onSurfaceVariant),
                ),
                const SizedBox(height: 26),
                TonalButtonTheme(
                  glass: LiquidGlassScope.of(c),
                  child: FilledButton.icon(
                    onPressed: add,
                    icon: const GlyphIcon(_plus),
                    label: Text(s.add),
                  ),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: g.busy ? null : () => _importFile(c, g),
                  child: Text(s.importFile),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final q = search.text.toLowerCase().trim();
    final entries = g.items
        .where(
          (e) => [
            e.issuer,
            e.account,
            e.folder,
          ].any((v) => v.toLowerCase().contains(q)),
        )
        .toList();
    final favorites = g.favorites(entries);
    return LayoutBuilder(
      builder: (c, box) {
        final columns = mobile ? 1 : math.max(1, (box.maxWidth / 318).floor());
        return CustomScrollView(
          key: const PageStorageKey('codes'),
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: _BarClearance(_pageTop(c)),
            ),
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SearchField(
                    controller: search,
                    hintText: s.search,
                    onChanged: (_) => setState(() {}),
                  ),
                  if (favorites.isNotEmpty) ...[
                    heading(c, s.favorites),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final e in favorites)
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                end: 10,
                              ),
                              child: SizedBox(
                                width: mobile ? 181 : 219,
                                child: _account(c, g, e, true),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                  heading(
                    c,
                    entries.isEmpty
                        ? s.noSearchResults
                        : '${s.all}  ·  ${c.numText(entries.length)}',
                  ),
                ],
              ),
            ),
            SliverPrismList(
              itemCount: (entries.length / columns).ceil(),
              gap: 12,
              estimatedItemExtent: 144,
              itemBuilder: (c, index) => Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var j = 0; j < columns; j++) ...[
                    if (j > 0) const SizedBox(width: 12),
                    Expanded(
                      child: index * columns + j < entries.length
                          ? _account(c, g, entries[index * columns + j], false)
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: _pageFoot(c, g))),
          ],
        );
      },
    );
  }

  Widget _account(BuildContext c, GlobalState g, Account item, bool compact) {
    final cs = c.colorScheme, s = c.l;
    void menu() => showFormSheet<void>(
      context: c,
      builder: (ctx) {
        void run(Future<void> Function() action) {
          Navigator.pop(ctx);
          c.attempt(action);
        }

        return sheetBody(ctx, item.title, [
          row(
            item.pinned ? s.unpin : s.pin,
            icon: Glyphs.pin,
            onTap: () => run(() => g.save(item.copyWith(pinned: !item.pinned))),
          ),
          row(
            item.favorite ? s.unfavorite : s.favorite,
            icon: _star,
            onTap: () =>
                run(() => g.save(item.copyWith(favorite: !item.favorite))),
          ),
          row(
            s.edit,
            icon: _options,
            onTap: () {
              Navigator.pop(ctx);
              showFormSheet<void>(
                context: c,
                builder: (_) => Editor(item: item),
              );
            },
          ),
          row(
            s.delete,
            icon: Glyphs.close,
            onTap: () => run(() async {
              if (await confirm(c, s.delete, s.deleteHelp)) {
                await g.remove(item.id);
              }
            }),
          ),
        ]);
      },
    );
    void copy() => c.attempt(
      () => g.copy(item),
      g.clearClipboard ? s.copied : s.manualClear,
    );
    final tone = Color.lerp(
      cs.primary,
      cs.tertiary,
      (item.title.runes.first % 7) / 7,
    )!;
    return GestureDetector(
      key: ValueKey((item.id, compact)),
      onLongPress: menu,
      onSecondaryTap: menu,
      child: Card(
        onPressed: copy,
        fill: compact
            ? cs.primaryContainer.withValues(alpha: .65)
            : cs.surfaceContainerLowest,
        padding: EdgeInsets.all(compact ? 13 : 17),
        radius: 22,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (!compact) ...[
                  Surface(
                    shape: AppShape.all(14),
                    color: tone.withValues(alpha: .12),
                    child: SizedBox.square(
                      dimension: 43,
                      child: Center(
                        child: Text(
                          item.title.characters.first.toUpperCase(),
                          style: AppTextStyle.title3
                              .of(c, emphasized: true)
                              .copyWith(color: tone),
                        ),
                      ),
                    ),
                  ),
                  _space,
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.headline.of(c),
                      ),
                      if (item.issuer.isNotEmpty || item.folder.isNotEmpty)
                        Text(
                          [
                            if (item.issuer.isNotEmpty) item.account,
                            if (item.folder.isNotEmpty) item.folder,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.footnote
                              .of(c)
                              .copyWith(color: cs.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                if (!compact) ...[
                  if (item.pinned)
                    GlyphIcon(Glyphs.pin, size: 18, color: cs.primary, fill: 1),
                  if (item.favorite)
                    GlyphIcon(_star, size: 17, color: cs.primary, fill: 1),
                  IconButton(
                    onPressed: menu,
                    tooltip: s.more,
                    icon: const GlyphIcon(Glyphs.more),
                  ),
                ],
              ],
            ),
            SizedBox(height: compact ? 8 : 20),
            CodeLine(item: item, compact: compact, service: g.secrets),
          ],
        ),
      ),
    );
  }
}

class CodeLine extends StatefulWidget {
  CodeLine({
    required Account item,
    required this.compact,
    required SecretService service,
    super.key,
  }) : period = item.period,
       digits = item.digits,
       source = item.sealedKey,
       masked = false,
       codeAt = ((time) => service.code(item, time));

  const CodeLine.quick({
    required this.period,
    required this.digits,
    required this.source,
    required this.masked,
    required this.codeAt,
    super.key,
  }) : compact = true;

  final int period, digits;
  final String source;
  final bool compact, masked;
  final Future<String> Function(int time) codeAt;
  @override
  State<CodeLine> createState() => _CodeLineState();
}

class _CodeLineState extends State<CodeLine> with WidgetsBindingObserver {
  Timer? timer;
  bool running = false;
  int seconds = 0;
  int? counter;
  String? code;
  bool failed = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = TickerMode.valuesOf(context).enabled;
    if (enabled == running) return;
    running = enabled;
    if (enabled) {
      tick();
    } else {
      timer?.cancel();
      counter = null;
      code = null;
    }
  }

  @override
  void didUpdateWidget(CodeLine old) {
    super.didUpdateWidget(old);
    if (old.source != widget.source ||
        old.masked != widget.masked ||
        old.period != widget.period) {
      counter = null;
      code = null;
      failed = false;
      tick();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) tick();
  }

  void tick() {
    timer?.cancel();
    if (!running) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final time = now ~/ 1000, period = widget.period;
    timer = Timer(Duration(milliseconds: 1001 - now % 1000), tick);
    setState(() => seconds = period - time % period);
    if (widget.masked || counter == time ~/ period) return;
    final stamp = counter = time ~/ period;
    final source = widget.source;
    code = null;
    widget
        .codeAt(time)
        .then(
          (value) {
            if (mounted &&
                counter == stamp &&
                source == widget.source &&
                !widget.masked) {
              setState(() {
                code = value;
                failed = false;
              });
            }
          },
          onError: (Object e) {
            if (mounted &&
                counter == stamp &&
                source == widget.source &&
                !widget.masked) {
              setState(() => failed = true);
            }
          },
        );
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final color = seconds <= 5 ? cs.error : cs.primary;
    final raw = code ?? '•' * widget.digits;
    final display = widget.masked
        ? '••••••'
        : raw.length == 5
        ? raw
        : '${raw.substring(0, raw.length ~/ 2)} ${raw.substring(raw.length ~/ 2)}';
    if (failed) return hint(context, context.l.storageError, error: true);
    return Row(
      children: [
        Flexible(
          fit: FlexFit.tight,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                display,
                textDirection: TextDirection.ltr,
                style:
                    (widget.compact
                            ? AppTextStyle.title2
                            : AppTextStyle.largeTitle)
                        .of(context, emphasized: true)
                        .copyWith(
                          letterSpacing: 1.5,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
              ),
            ),
          ),
        ),
        _space,
        Semantics(
          label: context.l.seconds(context.numText(seconds)),
          child: CustomPaint(
            painter: _Ring(seconds / widget.period, color),
            child: SizedBox.square(
              dimension: widget.compact ? 29 : 37,
              child: Center(
                child: FittedBox(
                  child: Text(
                    context.numText(seconds),
                    style: AppTextStyle.caption1
                        .of(context, emphasized: true)
                        .copyWith(color: color),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (!widget.compact) ...[
          _space,
          GlyphIcon(Glyphs.copy, color: cs.onSurfaceVariant, size: 19),
        ],
      ],
    );
  }
}

class _Ring extends CustomPainter {
  _Ring(this.progress, this.color);
  final double progress;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = color.withValues(alpha: .13);
    canvas.drawOval(rect, paint);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_Ring old) =>
      old.progress != progress || old.color != color;
}

Widget _pageMotion(bool slide, Widget child) => ClipRect(
  child: AnimatedSwitcher(
    duration: Duration(milliseconds: slide ? 290 : 190),
    switchInCurve: Curves.easeOutCubic,
    switchOutCurve: Curves.easeInCubic,
    layoutBuilder: (current, old) => Stack(
      fit: StackFit.expand,
      children: [
        for (final item in old) IgnorePointer(child: item),
        ?current,
      ],
    ),
    transitionBuilder: slide ? _slidePage : _fadePage,
    child: child,
  ),
);
Widget _fadePage(Widget child, Animation<double> progress) =>
    FadeTransition(opacity: progress, child: child);
Widget _slidePage(Widget child, Animation<double> progress) => AnimatedBuilder(
  animation: progress,
  child: child,
  builder: (context, page) {
    final reverse = progress.status == AnimationStatus.reverse;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return FractionalTranslation(
      translation: Offset((reverse != rtl ? -1 : 1) * (1 - progress.value), 0),
      child: page,
    );
  },
);

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.blurred,
    required this.mica,
    required this.child,
  });
  final bool blurred, mica;
  final Widget child;
  @override
  Widget build(BuildContext c) {
    final cs = c.colorScheme;
    final base = Theme.of(c).scaffoldBackgroundColor;
    return ClipRect(
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: mica
                  ? cs.chromeSurface.withValues(alpha: .5)
                  : cs.chromeSurface,
            ),
          ),
          if (blurred && !mica)
            Positioned.fill(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          cs.primary,
                          base,
                          cs.tertiary,
                          base,
                          cs.secondary,
                        ],
                        stops: const [0, .32, .48, .78, 1],
                      ),
                    ),
                  ),
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 44, sigmaY: 44),
                    child: ColoredBox(color: base.withValues(alpha: .76)),
                  ),
                ],
              ),
            ),
          child,
          PositionedDirectional(
            end: 0,
            top: 0,
            bottom: 0,
            child: ColoredBox(
              color: cs.onSurface.withValues(alpha: .07),
              child: const SizedBox(width: 1),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyCards extends StatelessWidget {
  const _EmptyCards();
  @override
  Widget build(BuildContext c) {
    final cs = c.colorScheme;
    Widget ticket(bool face) => Transform.rotate(
      angle: face ? .10 : -.17,
      child: Container(
        width: 145,
        height: 85,
        padding: const EdgeInsets.all(15),
        decoration: ShapeDecoration(
          shape: AppShape.all(21),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: face
                ? [cs.surfaceContainerLowest, cs.surfaceContainerLow]
                : [cs.primary, cs.tertiary],
          ),
          shadows: [
            BoxShadow(
              color: cs.primary.withValues(alpha: .14),
              blurRadius: 22,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                GlyphIcon(
                  _lock,
                  color: face ? cs.primary : cs.onPrimary,
                  size: 20,
                ),
                const SizedBox(width: 7),
                Container(
                  width: 45,
                  height: 6,
                  decoration: BoxDecoration(
                    color: (face ? cs.primary : cs.onPrimary).withValues(
                      alpha: .28,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const Spacer(),
                CustomPaint(
                  size: const Size.square(21),
                  painter: _Ring(.74, face ? cs.primary : cs.onPrimary),
                ),
              ],
            ),
            Row(
              children: [
                for (int i = 0; i < 6; i++) ...[
                  if (i > 0) SizedBox(width: i == 3 ? 15 : 7),
                  Container(
                    width: 11,
                    height: 11,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: face ? cs.primary : cs.onPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: 202,
        height: 157,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(top: 18, left: 8, child: ticket(false)),
            Positioned(bottom: 18, right: 10, child: ticket(true)),
          ],
        ),
      ),
    );
  }
}
