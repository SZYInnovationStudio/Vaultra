part of '../main.dart';

const _quickChannel = MethodChannel('cn.szystudio.vaultra/quick');

@pragma('vm:entry-point')
Future<void> quickViewMain() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  final model = ValueNotifier<Map?>(null);
  _quickChannel.setMethodCallHandler((call) async {
    if (call.method == 'clear') model.value = null;
    if (call.method == 'present') model.value = call.arguments as Map;
  });
  runApp(
    ValueListenableBuilder<Map?>(
      valueListenable: model,
      builder: (_, value, _) => value == null
          ? const SizedBox.shrink()
          : QuickView(value, key: ValueKey(value['token'])),
    ),
  );
  await _quickChannel.invokeMethod<void>('ready');
}

class QuickView extends StatefulWidget {
  const QuickView(this.data, {super.key});
  final Map data;
  @override
  State<QuickView> createState() => _QuickViewState();
}

class _QuickViewState extends State<QuickView> {
  final content = GlobalKey();
  bool measuring = false;
  int? lastHeight;

  @override
  void didUpdateWidget(QuickView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.data['locked'] != widget.data['locked']) measure();
  }

  void measure() {
    if (measuring) return;
    measuring = true;
    // Size while transparent. Wait for the new layout before the host
    // presents the first frame, including when switching monitor DPI.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      measuring = false;
      final height = content.currentContext?.size?.height.ceil();
      if (!mounted || height == null || lastHeight == height) return;
      lastHeight = height;
      final token = widget.data['token'];
      await _quickChannel.invokeMethod<void>('resize', [token, height]);
      if (!mounted) return;
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) await _quickChannel.invokeMethod<void>('paint', token);
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final themes = _buildThemes((
      seed: data['seed'] as int,
      background: data['background'] as int?,
      black: data['black'] as bool,
      style: ColorStyle.values[data['style'] as int],
      font: data['font'] as String,
    ));
    return PrismApp(
      theme: themes.light,
      darkTheme: themes.dark,
      themeMode: ThemeMode.values[data['mode'] as int],
      textScale: data['scale'] as double?,
      minTextScale: .8,
      maxTextScale: 1.4,
      debugShowCheckedModeBanner: false,
      locale: languages.firstWhere((l) => l.toLanguageTag() == data['locale']),
      supportedLocales: languages,
      localizationsDelegates: const [
        Strings.delegate,
        PrismStrings(),
        GlobalWidgetsLocalizations.delegate,
      ],
      home: Builder(builder: buildPanel),
    );
  }

  Widget buildPanel(BuildContext c) {
    // Prism's localized home may mount after its first frame.
    measure();
    final cs = c.colorScheme, s = c.l;
    final data = widget.data;
    final locked = data['locked'] == true;
    final items = locked ? <Map>[] : (data['items'] as List).cast<Map>();
    void dismiss() =>
        unawaited(_quickChannel.invokeMethod<void>('dismiss', data['token']));
    return Focus(
      autofocus: items.isEmpty && !locked,
      onKeyEvent: (node, event) {
        if (event is! KeyDownEvent) return KeyEventResult.ignored;
        if (event.logicalKey == LogicalKeyboardKey.escape) {
          dismiss();
        } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
          FocusManager.instance.primaryFocus?.nextFocus();
        } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
          FocusManager.instance.primaryFocus?.previousFocus();
        } else {
          return KeyEventResult.ignored;
        }
        return KeyEventResult.handled;
      },
      child: NotificationListener<SizeChangedLayoutNotification>(
        onNotification: (_) {
          measure();
          return false;
        },
        child: Surface(
          color: Theme.of(c).scaffoldBackgroundColor,
          child: SingleChildScrollView(
            child: SizeChangedLayoutNotifier(
              child: Padding(
                key: content,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const SizedBox(width: 5),
                        GlyphIcon(
                          locked ? _lock : _star,
                          color: cs.primary,
                          fill: 1,
                          size: 19,
                        ),
                        _space,
                        Expanded(
                          child: Text(
                            locked ? s.trayUnlock : s.favorites,
                            style: AppTextStyle.headline.of(c),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          onPressed: dismiss,
                          tooltip: s.close,
                          icon: const GlyphIcon(Glyphs.close, size: 18),
                        ),
                      ],
                    ),
                    if (locked)
                      _QuickGate(key: ValueKey(data['token']), data: data)
                    else if (items.isEmpty)
                      Card(
                        radius: 20,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 25,
                        ),
                        child: Column(
                          children: [
                            Text(
                              s.trayEmpty,
                              style: AppTextStyle.headline.of(c),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.trayEmptyHelp,
                              style: AppTextStyle.callout
                                  .of(c)
                                  .copyWith(color: cs.onSurfaceVariant),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    for (final (i, item) in items.indexed)
                      _QuickItem(
                        key: ValueKey(item['id']),
                        item: item,
                        token: data['token'] as int,
                        masked: data['masked'] as bool,
                        first: i == 0,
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
}

class _QuickGate extends StatefulWidget {
  const _QuickGate({required super.key, required this.data});
  final Map data;

  @override
  State<_QuickGate> createState() => _QuickGateState();
}

class _QuickGateState extends State<_QuickGate>
    with SingleTickerProviderStateMixin {
  final input = TextEditingController();
  final focus = FocusNode();
  late final shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  bool busy = false;
  Issue? error;

  @override
  void dispose() {
    shake.dispose();
    input.dispose();
    focus.dispose();
    super.dispose();
  }

  Future<void> submit({bool hello = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    Object? response;
    try {
      response = await _quickChannel.invokeMethod<Object>(
        hello ? 'hello' : 'verify',
        [widget.data['token'], hello ? '' : input.text],
      );
    } on PlatformException {
      response = Issue.storage.name;
    }
    if (!mounted) return;
    input.clear();
    // Only a fresh snapshot from the vault can replace the lock form.
    if (response == true) return;
    setState(() {
      busy = false;
      error =
          Issue.values.where((issue) => issue.name == response).firstOrNull ??
          Issue.auth;
    });
    if (!MediaQuery.disableAnimationsOf(context)) shake.forward(from: 0);
    if (widget.data['pinLength'] != null) focus.requestFocus();
  }

  @override
  Widget build(BuildContext c) {
    final s = c.l;
    final length = widget.data['pinLength'] as int?;
    return Card(
      radius: 20,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (length != null) ...[
            AnimatedBuilder(
              animation: shake,
              builder: (_, child) {
                final t = shake.value;
                return Transform.translate(
                  offset: Offset(8 * (1 - t) * math.sin(6 * math.pi * t), 0),
                  child: child,
                );
              },
              child: _pinInput(
                controller: input,
                focus: focus,
                length: length,
                compact: true,
                busy: busy,
                message: s.pinHint(c.numText(length)),
                onChanged: (value) {
                  if (error != null) setState(() => error = null);
                  if (value.length == length) unawaited(submit());
                },
                onEditingComplete: () {},
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (widget.data['hello'] == true) ...[
            Focus(
              autofocus: length == null,
              onKeyEvent: (_, event) {
                if (event is KeyDownEvent &&
                    event.logicalKey == LogicalKeyboardKey.enter) {
                  submit(hello: true);
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: FilledButton(
                onPressed: busy ? null : () => submit(hello: true),
                child: Text(s.hello),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Semantics(
            liveRegion: true,
            child: hint(
              c,
              error == null ? s.trayAuthScope : c.failure(error!),
              error: error != null,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickItem extends StatefulWidget {
  const _QuickItem({
    super.key,
    required this.item,
    required this.token,
    required this.masked,
    required this.first,
  });
  final Map item;
  final int token;
  final bool masked, first;
  @override
  State<_QuickItem> createState() => _QuickItemState();
}

class _QuickItemState extends State<_QuickItem> {
  Timer? timer;
  bool focused = false, copied = false, busy = false;
  List<Object> get args => [widget.token, widget.item['id'] as String];
  Future<void> copy() async {
    if (busy) return;
    busy = true;
    try {
      if (await _quickChannel.invokeMethod<bool>('copy', args) != true ||
          !mounted) {
        return;
      }
      setState(() => copied = true);
      timer?.cancel();
      timer = Timer(Duration(seconds: widget.masked ? 5 : 2), () {
        if (mounted) setState(() => copied = false);
      });
    } on PlatformException {
      if (mounted) context.notify(context.l.error, error: true);
    } finally {
      busy = false;
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext c) {
    final cs = c.colorScheme, s = c.l, item = widget.item;
    final detail = item['detail'] as String;
    final badge = _serviceBadge(c, item['title'] as String, compact: true);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Focus(
        autofocus: widget.first,
        onFocusChange: (value) {
          if (mounted) setState(() => focused = value);
        },
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              const [
                LogicalKeyboardKey.enter,
                LogicalKeyboardKey.numpadEnter,
                LogicalKeyboardKey.space,
              ].contains(event.logicalKey)) {
            copy();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: ExcludeFocus(
          child: Semantics(
            button: true,
            onTap: copy,
            label: s.copy,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 145),
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(21),
                color: focused ? cs.primary : cs.surfaceContainerLowest,
              ),
              child: Card(
                radius: 19,
                fill: cs.surfaceContainerLowest,
                padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
                onPressed: copy,
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (badge != null) ...[badge, _space],
                        Flexible(
                          child: Text(
                            item['title'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyle.headline.of(c),
                          ),
                        ),
                        if (detail.isNotEmpty) ...[
                          _space,
                          Flexible(
                            child: Text(
                              detail,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.footnote
                                  .of(c)
                                  .copyWith(color: cs.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: CodeLine.quick(
                            masked: widget.masked && !copied,
                            source: item['id'] as String,
                            period: item['period'] as int,
                            digits: item['digits'] as int,
                            codeAt: (_) async =>
                                await _quickChannel.invokeMethod<String>(
                                  'code',
                                  args,
                                ) ??
                                '••••••',
                          ),
                        ),
                        _space,
                        Surface(
                          shape: AppShape.all(22),
                          color: cs.primaryContainer,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 8,
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 145),
                              child: Row(
                                key: ValueKey(copied),
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  GlyphIcon(
                                    copied ? Glyphs.check : Glyphs.copy,
                                    size: 16,
                                    color: cs.onPrimaryContainer,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    copied ? s.trayCopied : s.copy,
                                    style: AppTextStyle.caption1
                                        .of(c, emphasized: true)
                                        .copyWith(color: cs.onPrimaryContainer),
                                  ),
                                ],
                              ),
                            ),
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
}
