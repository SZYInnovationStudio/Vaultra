part of '../main.dart';

class DesktopScope extends InheritedWidget {
  const DesktopScope({required this.session, required super.child, super.key});
  final DesktopSession session;

  static DesktopSession? maybeOf(BuildContext c) =>
      c.dependOnInheritedWidgetOfExactType<DesktopScope>()?.session;

  @override
  bool updateShouldNotify(DesktopScope oldWidget) =>
      session != oldWidget.session;
}

// Only the Windows main isolate owns this session. The second view has no
// database, secure storage or authentication plugins.
class DesktopSession with WidgetsBindingObserver {
  DesktopSession(this.state);
  final GlobalState state;
  static const channel = MethodChannel('cn.szystudio.vaultra/desktop');
  static const trayKey = TrayAccess.trayKey,
      withoutAuthKey = TrayAccess.withoutAuthKey,
      maskKey = 'windowsTrayMask',
      startupKey = 'windowsStartup',
      silentKey = 'windowsSilent',
      readyKey = 'windowsSilentReady';
  bool enabled(String key) => key == withoutAuthKey
      ? state.trayWithoutAuth
      : state.prefs.getBool(key) ?? false;
  bool get canStartSilent => enabled(trayKey) && enabled(startupKey);
  bool get silent => canStartSilent && enabled(silentKey);
  bool get _ready => state.setupStep == GlobalState.setupComplete;
  bool _firstDisplay = false, _writing = false;
  String? _language;
  int? _active;
  TrayAccess? _access;
  final _reveals = <String, DateTime>{};
  List<Account>? _entries;

  Locale get _locale {
    final name = state.prefs.getString('locale');
    return languages.where((l) => l.toLanguageTag() == name).firstOrNull ??
        basicLocaleListResolution(
          WidgetsBinding.instance.platformDispatcher.locales,
          languages,
        );
  }

  Future<void> _menu() async {
    final locale = _locale;
    final s = lookupStrings(locale);
    await channel.invokeMethod<void>('menu', [
      s.showMain,
      s.hideMain,
      s.exitApp,
      s.name,
    ]);
    _language = locale.toLanguageTag();
  }

  Future<void> start({required bool login}) async {
    channel.setMethodCallHandler(handle);
    WidgetsBinding.instance.addObserver(this);
    state.addListener(_changed);
    try {
      if (enabled(startupKey) &&
          (await channel.invokeMethod<bool>('registered')) != true) {
        await state.set(startupKey, false);
        await state.set(silentKey, false);
      }
      if (!enabled(trayKey)) return;
      await _menu();
      await channel.invokeMethod<void>('tray', true);
      _firstDisplay = silent && !enabled(readyKey);
      if (login && silent && enabled(readyKey) && _ready) {
        await channel.invokeMethod<void>('silent');
        state.didChangeAppLifecycleState(AppLifecycleState.hidden);
      }
    } on PlatformException {
      // A missing shell must leave a visible, usable main window.
      await state.set(trayKey, false);
      await state.set(silentKey, false);
    }
  }

  void dispose() {
    _clear();
    WidgetsBinding.instance.removeObserver(this);
    state.removeListener(_changed);
    channel.setMethodCallHandler(null);
  }

  Future<void> change(String key, bool next) async {
    if (_writing || (key == silentKey && next && !canStartSilent)) return;
    if (key == withoutAuthKey) {
      // Granting is handled by GateForm after a fresh challenge.
      if (!next) await state.setTrayWithoutAuth(false);
      return;
    }
    _writing = true;
    final previous = enabled(key);
    final method = key == trayKey
        ? 'tray'
        : key == startupKey
        ? 'startup'
        : null;
    try {
      if (key == trayKey && next) await _menu();
      if (method != null) await channel.invokeMethod<void>(method, next);
      try {
        if (key == trayKey && !next && state.trayWithoutAuth) {
          await state.setTrayWithoutAuth(false);
        }
        if (key != maskKey) {
          _firstDisplay = false;
          await state.set(readyKey, false);
          if (!next && key != silentKey) await state.set(silentKey, false);
        }
        await state.set(key, next);
      } catch (_) {
        if (method != null) await channel.invokeMethod<void>(method, previous);
        rethrow;
      }
    } finally {
      _writing = false;
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) => _changed();

  void _clear() {
    _access?.close();
    _access = null;
    _active = null;
    _entries = null;
    _reveals.clear();
  }

  void _changed() {
    if (enabled(trayKey) &&
        _language != null &&
        _language != _locale.toLanguageTag()) {
      unawaited(_menu());
    }
    if (_active != null && _access?.current != true) {
      _clear();
      unawaited(channel.invokeMethod<void>('dismiss'));
    } else if (_active != null && !identical(state.items, _entries)) {
      _present(_active!);
    }
  }

  // Only display metadata crosses into the popup. No credential, TOTP seed,
  // encrypted key or persisted preferences object is passed to it.
  void _present(int token) {
    final access = _access;
    if (_active != token || access == null || !access.current) return;
    _entries = state.items;
    final p = state.prefs;
    final entries = access.favorites;
    final palette = _paletteFor(p);
    unawaited(
      channel.invokeMethod<void>('present', {
        'token': token,
        'locale': _locale.toLanguageTag(),
        'mode': p.getInt('mode') ?? 0,
        'style': palette.style.index,
        'font': palette.font,
        'black': palette.black,
        'seed': palette.seed,
        'background': palette.background,
        'scale': (p.getBool('followScale') ?? true)
            ? null
            : (p.getInt('scale') ?? 100) / 100,
        if (!access.granted) ...{
          'locked': true,
          'hello': state.gate == Gate.biometric,
          if (state.gate == Gate.pin || state.fallback == Gate.pin)
            'pinLength': state.pinLength,
        },
        'masked': enabled(maskKey),
        'items': [
          for (final item in entries)
            {
              'id': item.id,
              'title': item.title,
              'detail': item.issuer.isEmpty ? item.folder : item.account,
              'period': item.period,
              'digits': item.digits,
            },
        ],
      }),
    );
  }

  Future<Object?> handle(MethodCall call) async {
    switch (call.method) {
      case 'shown':
        if (!state.foreground) {
          state.didChangeAppLifecycleState(AppLifecycleState.resumed);
        }
        if (_firstDisplay && silent && _ready) {
          _firstDisplay = false;
          await state.set(readyKey, true);
        }
      case 'hidden':
        _clear();
        state.lock();
        // SW_HIDE may leave Flutter reporting an active main window. Avoid
        // auto-starting a main-window Hello prompt when closing to the tray.
        state.didChangeAppLifecycleState(AppLifecycleState.hidden);
      case 'closed':
        _clear();
      case 'open':
        _clear();
        if (!enabled(trayKey) || !_ready) {
          await channel.invokeMethod<void>('dismiss');
          return null;
        }
        final token = call.arguments as int;
        _active = token;
        _access = TrayAccess(state);
        _present(token);
      case 'verify':
      case 'hello':
        final args = call.arguments as List;
        final access = _access;
        if (access == null ||
            args.first != _active ||
            !access.current ||
            access.granted) {
          return null;
        }
        try {
          await access.verify(
            args[1] as String,
            lookupStrings(_locale),
            hello: call.method == 'hello',
          );
          if (access != _access || !access.granted) return null;
          _present(_active!);
          return true;
        } on Issue catch (issue) {
          return issue.name;
        }
      case 'copy':
      case 'code':
        final args = call.arguments as List;
        final id = args[1] as String;
        final access = _access;
        if (access == null || args.first != _active || !access.granted) {
          return null;
        }
        if (call.method == 'copy') {
          if (!await access.copy(id) || access != _access) return null;
          _reveals[id] = DateTime.now().add(const Duration(seconds: 5));
          return true;
        }
        if (enabled(maskKey) && _reveals[id]?.isAfter(DateTime.now()) != true) {
          return null;
        }
        return access.code(id);
    }
    return null;
  }
}

class _DesktopSettings extends StatefulWidget {
  const _DesktopSettings(this.desktop);
  final DesktopSession desktop;
  @override
  State<_DesktopSettings> createState() => _DesktopSettingsState();
}

class _DesktopSettingsState extends State<_DesktopSettings> {
  bool busy = false;
  @override
  Widget build(BuildContext c) {
    final s = c.l, d = widget.desktop;
    Widget toggle(
      String title,
      Glyph icon,
      String key, {
      String? detail,
      bool available = true,
    }) => row(
      title,
      icon: icon,
      detail: detail,
      trailing: Switch(
        key: ValueKey(key),
        value: d.enabled(key),
        onChanged: !available || busy
            ? null
            : (value) async {
                setState(() => busy = true);
                try {
                  if (key == DesktopSession.withoutAuthKey && value) {
                    await showFormSheet<void>(
                      context: c,
                      builder: (_) =>
                          GateForm(state: d.state, approveTray: true),
                    );
                  } else {
                    await d.change(key, value);
                  }
                } catch (_) {
                  if (c.mounted) c.notify(s.desktopError, error: true);
                } finally {
                  if (mounted) setState(() => busy = false);
                }
              },
      ),
    );
    return group([
      toggle(s.trayEnabled, _tray, DesktopSession.trayKey, detail: s.trayHelp),
      toggle(
        s.trayMask,
        Glyphs.eyeOff,
        DesktopSession.maskKey,
        detail: s.trayMaskHelp,
        available: d.enabled(DesktopSession.trayKey),
      ),
      toggle(
        s.trayWithoutAuth,
        _shield,
        DesktopSession.withoutAuthKey,
        detail: d.state.gate == Gate.off || !d.enabled(DesktopSession.trayKey)
            ? s.trayAuthNeeds
            : s.trayAuthWarning,
        available:
            d.state.gate != Gate.off && d.enabled(DesktopSession.trayKey),
      ),
      toggle(s.autoStart, _power, DesktopSession.startupKey),
      toggle(
        s.silentStart,
        _quiet,
        DesktopSession.silentKey,
        available: d.canStartSilent,
        detail: d.canStartSilent ? s.silentFirst : s.silentNeeds,
      ),
      row(
        s.exitApp,
        icon: _exit,
        onTap: () =>
            c.attempt(() => DesktopSession.channel.invokeMethod<void>('quit')),
      ),
    ]);
  }
}

const _tray = Glyph([
  GlyphPath(
    'M3 12.5 L6.3 5.8 Q6.7 5 7.6 5 H16.4 Q17.3 5 17.7 5.8 L21 12.5 V17 Q21 19 19 19 H5 Q3 19 3 17 Z',
  ),
  GlyphPath('M3.5 12.5 H8 L9.5 15 H14.5 L16 12.5 H20.5', role: _detail),
]);
const _power = Glyph([
  GlyphPath('M12 3V11 M6.5 6.3 A8.1 8.1 0 1 0 17.5 6.3', role: _line),
]);
const _quiet = Glyph([
  GlyphPath('M20.4 14.1 A8.8 8.8 0 0 1 9.9 3.6 A8.65 8.65 0 1 0 20.4 14.1 Z'),
]);
const _exit = Glyph([
  GlyphPath(
    'M10 4H5 Q3.5 4 3.5 5.5 V18.5 Q3.5 20 5 20 H10 M9 12H21 M16.7 7.7L21 12L16.7 16.3',
    role: _line,
  ),
]);
