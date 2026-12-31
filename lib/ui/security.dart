part of '../main.dart';

String _authLabel(Strings s) => Device.mobileSecurity ? s.bio : s.hello;

void openGate(
  BuildContext c,
  GlobalState g, {
  bool disable = false,
  Gate initial = Gate.pin,
}) {
  showFormSheet<void>(
    context: c,
    builder: (_) => GateForm(state: g, disable: disable, initial: initial),
  );
}

class LockView extends ConsumerWidget {
  const LockView({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(globalProvider);
    return Surface(
      color: context.colorScheme.surface,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              26,
              24,
              26,
              24 + MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 352),
              child: Column(
                children: [
                  GlyphIcon(
                    _lock,
                    size: 44,
                    color: context.colorScheme.primary,
                  ),
                  _gap,
                  Text(
                    context.l.locked,
                    style: AppTextStyle.title1.of(context, emphasized: true),
                  ),
                  _gap,
                  GateForm(state: g, unlock: true),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _pinInput({
  required TextEditingController controller,
  required FocusNode focus,
  required int length,
  required String message,
  required bool busy,
  required ValueChanged<String> onChanged,
  required VoidCallback onEditingComplete,
  bool compact = false,
}) => TextField(
  controller: controller,
  focusNode: focus,
  autofocus: true,
  decoration: InputDecoration(hintText: message),
  obscureText: true,
  readOnly: busy,
  enableInteractiveSelection: !compact,
  textAlign: compact ? TextAlign.center : TextAlign.start,
  autocorrect: false,
  enableSuggestions: false,
  enableIMEPersonalizedLearning: false,
  keyboardType: TextInputType.number,
  inputFormatters: [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(length),
  ],
  onChanged: onChanged,
  onEditingComplete: onEditingComplete,
);

class GateForm extends StatefulWidget {
  const GateForm({
    super.key,
    required this.state,
    this.unlock = false,
    this.disable = false,
    this.approveTray = false,
    this.initial = Gate.pin,
  });
  final GlobalState state;
  final Gate initial;
  final bool unlock, disable, approveTray;
  @override
  State<GateForm> createState() => _GateFormState();
}

class _GateFormState extends State<GateForm>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  final ctrl = TextEditingController();
  final pinFocus = FocusNode();
  late final shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
  );
  late bool checking = widget.state.gate != Gate.off;
  late Gate mode = checking ? widget.state.gate : widget.initial;
  late int length = widget.state.pinLength;
  Object? error;
  String? first;
  int refresh = 0;
  bool busy = false, pending = false;
  int? authorizedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (checking && mode == Gate.biometric) {
      pending = true;
      schedulePrompt();
    }
  }

  void schedulePrompt() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !pending || busy || !widget.state.needsPrompt) return;
      if (!widget.unlock && widget.state.locked) return;
      pending = false;
      submit(bio: true);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      clear();
      first = null;
      authorizedAt = null;
      checking = widget.state.gate != Gate.off;
      if (checking) mode = widget.state.gate;
      pending = widget.unlock && mode == Gate.biometric;
      if (mounted) {
        setState(() {
          error = null;
        });
      }
    } else if (state == AppLifecycleState.resumed && pending) {
      schedulePrompt();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    shake.dispose();
    pinFocus.dispose();
    ctrl.dispose();
    super.dispose();
  }

  void clear() {
    ctrl.clear();
    refresh++;
  }

  void inputStarted() {
    if (error != null) {
      shake.stop();
      shake.reset();
      setState(() => error = null);
    }
  }

  void reject(Object issue) {
    error = issue;
    clear();
    if (!MediaQuery.disableAnimationsOf(context)) shake.forward(from: 0);
    if (Device.mobileSecurity) unawaited(HapticFeedback.lightImpact());
    if (mode == Gate.pin) pinFocus.requestFocus();
  }

  Widget credential(BuildContext c) {
    final pin = mode == Gate.pin;
    final invalid = error != null && error != Issue.bio;
    final fieldColor = invalid ? c.colorScheme.error : c.colorScheme.primary;
    final message = pin ? c.l.pinHint(c.numText(length)) : c.l.draw;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        hint(c, message, error: invalid),
        const SizedBox(height: 8),
        AnimatedBuilder(
          animation: shake,
          builder: (_, child) {
            final t = shake.value;
            return Transform.translate(
              offset: Offset(9 * (1 - t) * math.sin(t * math.pi * 6), 0),
              child: child,
            );
          },
          child: pin
              ? _pinInput(
                  controller: ctrl,
                  focus: pinFocus,
                  length: length,
                  message: message,
                  busy: busy,
                  onChanged: (value) {
                    if (busy) return;
                    inputStarted();
                    if (widget.unlock && value.length == length) {
                      unawaited(submit());
                    }
                  },
                  onEditingComplete: () {
                    if (!widget.unlock) unawaited(submit());
                  },
                )
              : Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: IgnorePointer(
                      ignoring: busy,
                      child: _Pattern(
                        key: ValueKey(refresh),
                        color: fieldColor,
                        start: inputStarted,
                        completed: (value) {
                          if (busy) return;
                          ctrl.text = value;
                          if (widget.unlock && value.isNotEmpty) {
                            if (value.length < 4) {
                              setState(() => reject(Issue.weak));
                            } else {
                              unawaited(submit());
                            }
                          }
                        },
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Future<void> submit({bool bio = false, bool credential = false}) async {
    if (busy) return;
    final g = widget.state;
    final epoch = g.epoch;
    if (widget.unlock != g.locked || !g.foreground) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final value = ctrl.text;
      if (checking) {
        if (bio) {
          await g.authenticate(
            context.l,
            unlock: widget.unlock,
            deviceCredential: credential,
          );
        } else {
          await g.verify(value, unlock: widget.unlock);
        }
        if (widget.unlock || !mounted || epoch != g.epoch) return;
        if (widget.approveTray) {
          await g.setTrayWithoutAuth(true);
          if (mounted) Navigator.pop(context);
          return;
        }
        if (widget.disable) {
          await g.configure(Gate.off, '');
          if (mounted) Navigator.pop(context);
          return;
        }
        authorizedAt = epoch;
        checking = false;
        mode = g.setupStep == 1 || widget.initial == Gate.biometric
            ? widget.initial
            : g.fallback ?? (g.gate == Gate.biometric ? Gate.pin : g.gate);
        clear();
      } else {
        if (g.gate != Gate.off && authorizedAt != epoch) throw Issue.auth;
        if (mode == Gate.biometric) {
          await g.authenticate(context.l, enroll: true);
          if (mounted) Navigator.pop(context);
          return;
        }
        if (mode == Gate.pin && value.length != length ||
            mode == Gate.pattern && value.length < 4) {
          throw Issue.weak;
        }
        if (first == null) {
          first = value;
          clear();
          return;
        }
        if (value != first) {
          first = null;
          throw Issue.mismatch;
        }
        await g.configure(mode, value);
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted && epoch == g.epoch) {
        if (bio) {
          error = e;
          if (checking) mode = g.fallback ?? Gate.biometric;
          clear();
        } else {
          reject(e);
        }
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
        if (pending) schedulePrompt();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context, s = c.l, g = widget.state;
    final choosing = !checking && first == null, bio = mode == Gate.biometric;
    final auth = _authLabel(s);
    final content = <Widget>[
      if (widget.approveTray) ...[hint(c, s.trayAuthWarning), _gap],
      if (checking && !widget.unlock) ...[Text(s.current), _gap],
      if (first != null) ...[Text(s.again), _gap],
      if (choosing && widget.initial != Gate.biometric) ...[
        SegmentedControl<Gate>(
          segments: [
            (Gate.pin, s.pinCode),
            if (Device.mobileSecurity) (Gate.pattern, s.pattern),
            (Gate.biometric, auth),
          ],
          value: mode,
          onChanged: (v) {
            if (busy) return;
            FocusScope.of(c).unfocus();
            setState(() {
              mode = v;
              clear();
              error = null;
            });
          },
        ),
        _gap,
      ],
      if (choosing && mode == Gate.pin) ...[
        hint(c, s.pinSize),
        const SizedBox(height: 8),
        SegmentedControl<int>(
          segments: [
            for (final i in [4, 6, 8, 10, 12]) (i, c.numText(i)),
          ],
          value: length,
          onChanged: (v) => setState(() {
            length = v;
            clear();
          }),
        ),
        _gap,
      ],
      if (bio) ...[
        if (widget.initial != Gate.biometric)
          Center(
            child: Text(
              auth,
              style: AppTextStyle.title3.of(c, emphasized: true),
            ),
          ),
        const SizedBox(height: 8),
        hint(
          c,
          checking
              ? s.bioPrompt
              : (g.gate == Gate.pin ||
                    g.gate == Gate.pattern ||
                    g.fallback != null)
              ? s.keepFallback
              : s.bioStandalone,
        ),
        _gap,
      ] else
        credential(c),
      if (error != null) ...[
        Semantics(
          liveRegion: true,
          child: hint(c, c.failure(error!), error: true),
        ),
        _gap,
      ],
      if (!widget.unlock || bio)
        FilledButton(
          onPressed: busy ? null : () => submit(bio: bio),
          child: Text(
            bio
                ? (checking ? s.retry : s.enable)
                : widget.approveTray
                ? s.enable
                : widget.disable
                ? s.disable
                : first == null
                ? s.next
                : s.save,
          ),
        ),
      if (checking && g.gate == Gate.biometric && !bio)
        TextButton(
          onPressed: busy ? null : () => submit(bio: true),
          child: Text(auth),
        ),
      if (checking &&
          bio &&
          Device.mobileSecurity &&
          g.fallback == null &&
          error != null)
        TextButton(
          onPressed: busy ? null : () => submit(bio: true, credential: true),
          child: Text(s.deviceCredential),
        ),
    ];
    return widget.unlock
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: content,
          )
        : sheetBody(
            c,
            widget.approveTray
                ? s.trayWithoutAuth
                : widget.disable
                ? s.disable
                : widget.initial == Gate.biometric
                ? auth
                : s.access,
            content,
          );
  }
}

class _Pattern extends StatefulWidget {
  const _Pattern({
    super.key,
    required this.color,
    required this.start,
    required this.completed,
  });
  final Color color;
  final VoidCallback start;
  final ValueChanged<String> completed;
  @override
  State<_Pattern> createState() => _PatternState();
}

Offset _point(int i) => Offset(36 + 72.0 * (i % 3), 36 + 72.0 * (i ~/ 3));

class _PatternState extends State<_Pattern> {
  int? pointer;
  Offset? cursor;
  final points = <int>[];

  // Interpolate the stroke so a quick sweep does not skip a touched node.
  void trace(Offset position) {
    final from = cursor ?? position;
    final delta = position - from;
    final steps = (delta.distance / 6).ceil().clamp(1, 100);
    for (int k = 1; k <= steps; k++) {
      final sample = from + delta * (k / steps);
      for (int i = 0; i < 9; i++) {
        if (!points.contains(i) &&
            (_point(i) - sample).distanceSquared <= 25 * 25) {
          points.add(i);
        }
      }
    }
    cursor = position;
  }

  void begin(PointerDownEvent event) {
    if (pointer != null) return;
    pointer = event.pointer;
    widget.start();
    widget.completed('');
    setState(() {
      points.clear();
      trace(event.localPosition);
    });
  }

  void finish(PointerEvent event, {bool cancel = false}) {
    if (event.pointer != pointer) return;
    setState(() {
      if (cancel) {
        points.clear();
      } else {
        trace(event.localPosition);
      }
      pointer = null;
      cursor = null;
    });
    if (!cancel && points.isNotEmpty) widget.completed(points.join());
  }

  @override
  Widget build(BuildContext c) => RawGestureDetector(
    // Own drags that begin on the grid, including straight vertical gestures
    // inside a scrollable lock screen or form sheet.
    gestures: <Type, GestureRecognizerFactory>{
      EagerGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
            EagerGestureRecognizer.new,
            (_) {},
          ),
    },
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: begin,
      onPointerMove: (e) {
        if (e.pointer == pointer) setState(() => trace(e.localPosition));
      },
      onPointerUp: finish,
      onPointerCancel: (e) => finish(e, cancel: true),
      child: CustomPaint(
        key: const ValueKey('patternGrid'),
        size: const Size.square(216),
        painter: _PatternPaint([...points], widget.color, cursor),
      ),
    ),
  );
}

class _PatternPaint extends CustomPainter {
  _PatternPaint(this.list, this.color, this.cursor);
  final List<int> list;
  final Color color;
  final Offset? cursor;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    final paint = Paint()
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..color = color;
    for (int i = 1; i < list.length; i++) {
      canvas.drawLine(_point(list[i - 1]), _point(list[i]), paint);
    }
    if (list.isNotEmpty && cursor != null) {
      canvas.drawLine(
        _point(list.last),
        cursor!,
        paint..color = color.withValues(alpha: .52),
      );
    }
    for (int i = 0; i < 9; i++) {
      final active = list.contains(i);
      canvas.drawCircle(
        _point(i),
        19,
        paint..color = color.withValues(alpha: active ? .19 : .09),
      );
      canvas.drawCircle(
        _point(i),
        active ? 8 : 6,
        paint..color = color.withValues(alpha: active ? 1 : .5),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PatternPaint old) =>
      old.cursor != cursor || old.color != color || !listEquals(old.list, list);
}
