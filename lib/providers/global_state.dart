import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/totp.dart';
import '../l10n/strings.dart';
import '../data/database.dart';
import '../data/device.dart';
import '../data/secret_service.dart';

part 'tray_access.dart';

final globalProvider = ChangeNotifierProvider<GlobalState>(
  (ref) => GlobalState.instance,
);

enum Policy { off, daily, changes }

enum Gate { off, pin, pattern, biometric }

typedef AuthPrompt = Future<bool> Function(
  Strings labels, {
  required bool deviceCredential,
});

class GlobalState extends ChangeNotifier with WidgetsBindingObserver {
  static late final GlobalState instance;
  GlobalState(
    this.db,
    this.safe,
    this.prefs, {
    this.prompt = Device.authenticate,
  });
  final AuthPrompt prompt;
  final Safe safe;
  final VaultDb db;
  final SharedPreferences prefs;
  late final SecretService secrets;
  List<Account> items = [];

  List<Account> favorites([Iterable<Account>? entries]) {
    // Keep ties in dashboard order and avoid sorting the entire vault.
    final top = <Account>[];
    for (final item in entries ?? items) {
      if (!item.favorite) continue;
      var i = top.length;
      while (i > 0 && top[i - 1].uses < item.uses) {
        i--;
      }
      if (i == 3) continue;
      top.insert(i, item);
      if (top.length > 3) top.removeLast();
    }
    return top;
  }

  bool locked = true, busy = false, backupFailed = false;
  Gate gate = Gate.off;
  bool get hidden => prefs.getBool('hide') ?? true;
  Gate? fallback;
  bool _promptActive = false, _checkingCredential = false;
  bool _trayWithoutAuth = false;
  bool get trayWithoutAuth => _trayWithoutAuth;
  int get epoch => _epoch;
  bool get foreground => !_backgrounded;
  bool get needsPrompt =>
      gate == Gate.biometric && foreground && !_promptActive;
  int get pinLength => prefs.getInt('pinLength') ?? 4;
  String get path => prefs.getString('dir') ?? '';
  int get last => prefs.getInt('last') ?? 0;
  String get lastPath => prefs.getString('lastPath') ?? '';
  int get size => prefs.getInt('bytes') ?? 0;
  Policy get policy => Policy.values[prefs.getInt('policy') ?? 0];
  bool get clearClipboard => prefs.getBool('clear') ?? true;
  bool nudge = false;
  // Keep persisted 1.3.0 step numbers (0 through 4) unchanged.
  static const welcomeStep = -1;
  static const setupComplete = 4;
  int get setupStep => prefs.getInt('setupStep') ?? setupComplete;

  Future<void> advanceSetup(int step) async {
    if (locked || step < 0 || step > setupComplete) return;
    // An explicit skip of the lock step also dismisses the first-account nudge.
    if (step >= 2 && gate == Gate.off) {
      if (!await prefs.setBool('nudged', true)) throw Issue.storage;
      nudge = false;
    }
    await set('setupStep', step);
  }

  Timer? _daily, _clear;
  String? _copied;
  DateTime? _expires;
  int _epoch = 0;
  bool _backgrounded = false;
  static const systemDialogLimit = Duration(seconds: 60);
  Object? _systemDialog;
  DateTime? _dialogDeadline;
  Timer? _dialogTimer;
  bool _disposed = false;
  bool wallpaperUnavailable = false;
  int _colorRequest = 0;
  bool get followsWallpaper =>
      prefs.getInt('accentSource') == 1 ||
      prefs.getInt('backgroundSource') == 1;

  Future<void> refreshWallpaper({String? select}) async {
    if (select == null && !followsWallpaper) return;
    final request = ++_colorRequest;
    try {
      final color = await Device.wallpaper();
      if (_disposed || request != _colorRequest) return;
      final changed = prefs.getInt('wallpaper') != color;
      if (!changed && !wallpaperUnavailable && select == null) return;
      wallpaperUnavailable = false;
      if (changed) {
        await prefs.setInt('wallpaper', color);
      }
      if (select != null) await prefs.setInt(select, 1);
      if (!_disposed) notifyListeners();
    } catch (_) {
      if (_disposed || request != _colorRequest) return;
      wallpaperUnavailable = true;
      notifyListeners();
      if (select != null) throw Issue.wallpaper;
    }
  }

  Future<void> setPalette({
    required List<int> colors,
    required int selected,
    bool reset = false,
    bool useColor = true,
  }) async {
    if (!await prefs.setStringList(
      'palette',
      colors.map((v) => v.toString()).toList(),
    )) {
      throw Issue.storage;
    }
    await prefs.setInt('accent', selected);
    if (useColor) await prefs.setInt('accentSource', 0);
    if (reset) await prefs.setInt('style', 0);
    notifyListeners();
  }

  Future<void> setColorSource(String key, int source, {int? color}) async {
    _colorRequest++;
    if (source == 1) return refreshWallpaper(select: key);
    if (color != null) {
      await prefs.setInt(source == 0 ? 'accent' : '${key}Color', color);
    }
    await set(key, source);
  }

  Future<void> init() async {
    await Device.hide(hidden);
    // SQLite opens on its own isolate. Read the lock policy while it starts,
    // but require both results before deciding whether a key can be created.
    final (accounts, credential) = await (
      db.load(),
      safe.read('access.v1'),
    ).wait;
    items = accounts;
    secrets = await SecretService.connect(safe, empty: items.isEmpty);
    if (credential != null) {
      final record = jsonDecode(credential) as Map;
      gate = Gate.values.byName(record['type']);
      if (gate == Gate.off) throw Issue.storage;
      _trayWithoutAuth =
          !Device.mobileSecurity && record[TrayAccess.withoutAuthKey] == true;
      if (gate == Gate.biometric) {
        if (record['fallback'] != null) {
          fallback = Gate.values.byName(record['fallback']['type']);
        }
      } else if (Device.mobileSecurity && prefs.getBool('bio') == true) {
        // Migrate an opted-in secondary method without removing its PIN.
        await safe.write(
          'access.v1',
          jsonEncode({'type': Gate.biometric.name, 'fallback': record}),
        );
        fallback = gate;
        gate = Gate.biometric;
      }
      if (prefs.containsKey('bio')) await prefs.remove('bio');
    } else if (prefs.getBool('enabled') == true) {
      throw Issue.storage;
    }
    // An old vault may be empty. Only start setup for a new installation key.
    if (!prefs.containsKey('setupStep') ||
        items.isNotEmpty && setupStep < setupComplete) {
      final fresh =
          secrets.newInstallation && items.isEmpty && gate == Gate.off;
      if (!await prefs.setInt(
        'setupStep',
        fresh ? welcomeStep : setupComplete,
      )) {
        throw Issue.storage;
      }
    }
    locked = gate != Gate.off;
    backupFailed = prefs.getBool('backupFailed') ?? false;
    WidgetsBinding.instance.addObserver(this);
    Device.channel.setMethodCallHandler((call) async {
      if (call.method == 'wallpaperChanged') await refreshWallpaper();
    });
    unawaited(refreshWallpaper());
    _daily = Timer.periodic(const Duration(minutes: 15), (_) => checkDue());
    checkDue();
  }

  Future<void> set(String name, Object value) async {
    if (name == 'hide') await Device.hide(value as bool);
    final ok = await switch (value) {
      String s => prefs.setString(name, s),
      int i => prefs.setInt(name, i),
      bool b => prefs.setBool(name, b),
      _ => throw Issue.storage,
    };
    if (!ok) throw Issue.storage;
    notifyListeners();
  }

  // Only user-initiated system UI can claim a single background transition.
  // The platform may deliver the result either before or after resumed.
  Future<T> systemDialog<T>(Future<T> Function() open) async {
    if (locked || !foreground || gate == Gate.off) return open();
    final token = Object();
    _systemDialog = token;
    try {
      return await open();
    } finally {
      if (identical(_systemDialog, token)) _systemDialog = null;
    }
  }

  void _endDialogReturn() {
    _dialogDeadline = null;
    _dialogTimer?.cancel();
    _dialogTimer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Check elapsed time as well as the timer: Android can suspend Dart.
      final deadline = _dialogDeadline;
      if (_backgrounded &&
          (deadline == null || !DateTime.now().isBefore(deadline))) {
        lock();
      }
      _endDialogReturn();
      if (_backgrounded || Device.mobileSecurity) unawaited(refreshWallpaper());
      _backgrounded = false;
      _clearExpired();
      checkDue();
      return;
    }

    // Losing focus alone (e.g. permission dialogs) is not a background trip.
    if (state != AppLifecycleState.hidden &&
        state != AppLifecycleState.paused) {
      return;
    }
    if (_backgrounded) return;
    _backgrounded = true;
    _epoch++; // Invalidate stale authentication even during a picker round trip.
    final fromDialog = _systemDialog != null;
    _systemDialog = null;
    if (fromDialog && !locked && gate != Gate.off) {
      _dialogDeadline = DateTime.now().add(systemDialogLimit);
      _dialogTimer = Timer(systemDialogLimit, lock);
    } else {
      lock();
    }
  }

  void lock() {
    _systemDialog = null;
    _endDialogReturn();
    if (locked || gate == Gate.off) return;
    _epoch++;
    locked = true;
    FocusManager.instance.primaryFocus?.unfocus();
    notifyListeners();
  }

  static String _verifier(String salt, String value) =>
      sha256.convert(utf8.encode('$salt:$value')).toString();

  Future<void> authenticate(
    Strings labels, {
    bool enroll = false,
    bool unlock = false,
    bool deviceCredential = false,
  }) async {
    if (_promptActive ||
        !foreground ||
        (enroll ? locked : gate != Gate.biometric)) {
      throw Issue.auth;
    }
    if (deviceCredential && (enroll || fallback != null)) throw Issue.bio;
    final epoch = _epoch;
    _promptActive = true;
    try {
      bool accepted;
      try {
        accepted = await prompt(labels, deviceCredential: deviceCredential);
      } catch (_) {
        throw Issue.bio;
      }
      if (!accepted || epoch != _epoch || !foreground) throw Issue.bio;
      if (enroll) {
        await _configure(Gate.biometric, '');
      } else if (unlock) {
        _unlockVerified();
      }
    } finally {
      _promptActive = false;
    }
  }

  Future<void> configure(Gate mode, String value) {
    if (mode == Gate.biometric) throw Issue.auth;
    return _configure(mode, value);
  }

  Future<void> _configure(Gate mode, String value) async {
    if (locked || !foreground) throw Issue.auth;
    if (mode == Gate.pin && !RegExp(r'^[0-9]{4,12}$').hasMatch(value)) {
      throw Issue.weak;
    }
    if (mode == Gate.pattern &&
        (!RegExp(r'^[0-8]{4,9}$').hasMatch(value) ||
            value.split('').toSet().length != value.length)) {
      throw Issue.weak;
    }
    final salt = newId();
    if (mode == Gate.off) {
      await prefs.setBool('enabled', false);
      await safe.write('access.v1', null);
      fallback = null;
    } else if (mode == Gate.biometric) {
      final previous = await safe.read('access.v1');
      if (locked || !foreground) throw Issue.auth;
      final record = previous == null ? null : jsonDecode(previous) as Map;
      final secondary = gate == Gate.biometric ? (record?['fallback']) : record;
      await safe.write(
        'access.v1',
        jsonEncode({'type': mode.name, 'fallback': ?secondary}),
      );
      fallback = secondary == null
          ? null
          : Gate.values.byName(secondary['type']);
      await prefs.setBool('enabled', true);
    } else {
      await safe.write(
        'access.v1',
        jsonEncode({
          'type': mode.name,
          'salt': salt,
          'verifier': _verifier(salt, value),
        }),
      );
      fallback = null;
      if (mode == Gate.pin) await prefs.setInt('pinLength', value.length);
      await prefs.setBool('enabled', true);
    }
    gate = mode;
    _trayWithoutAuth = false;
    if (mode == Gate.off) {
      locked = false;
    } else if (!foreground) {
      lock();
    }
    await prefs.setString('gate', mode.name);
    await prefs.setInt('failures', 0);
    await prefs.setInt('until', 0);
    notifyListeners();
  }

  // Store consent with this app lock so changing credentials revokes it.
  Future<void> setTrayWithoutAuth(bool enabled) async {
    final revision = epoch;
    bool allowed() =>
        !Device.mobileSecurity &&
        !locked &&
        foreground &&
        epoch == revision &&
        gate != Gate.off &&
        (!enabled || prefs.getBool(TrayAccess.trayKey) == true);
    if (!allowed()) throw Issue.auth;
    final raw = await safe.read('access.v1');
    if (!allowed() || raw == null) throw Issue.auth;
    final record = jsonDecode(raw) as Map<String, dynamic>;
    if (record['type'] != gate.name) throw Issue.auth;
    if (enabled) {
      record[TrayAccess.withoutAuthKey] = true;
    } else {
      record.remove(TrayAccess.withoutAuthKey);
    }
    await safe.write('access.v1', jsonEncode(record));
    _trayWithoutAuth = enabled;
    notifyListeners();
  }

  Future<void> verify(String input, {bool unlock = true}) async {
    final epoch = _epoch;
    await _checkCredential(input);
    if (epoch != _epoch || !foreground) throw Issue.auth;
    if (unlock) _unlockVerified();
  }

  // Both surfaces share the counter and serialize attempts across windows.
  Future<void> _checkCredential(String input) async {
    if (_checkingCredential) throw Issue.wait;
    _checkingCredential = true;
    try {
      await _compareCredential(input);
    } finally {
      _checkingCredential = false;
    }
  }

  Future<void> _compareCredential(String input) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    if ((prefs.getInt('until') ?? 0) > now) throw Issue.wait;
    final stored = await safe.read('access.v1');
    if (stored == null) throw Issue.auth;
    final root = jsonDecode(stored) as Map;
    final record = root['type'] == Gate.biometric.name
        ? root['fallback']
        : root;
    if (record == null ||
        ![Gate.pin.name, Gate.pattern.name].contains(record['type'])) {
      throw Issue.auth;
    }
    final actual = _verifier(record['salt'], input);
    final expected = record['verifier'] as String;
    var diff = expected.length ^ actual.length;
    for (var i = 0; i < min(actual.length, expected.length); i++) {
      diff |= actual.codeUnitAt(i) ^ expected.codeUnitAt(i);
    }
    if (diff != 0) {
      final count = (prefs.getInt('failures') ?? 0) + 1;
      await prefs.setInt('failures', count);
      if (count >= 5) {
        await prefs.setInt('until', now + 30000 * min(10, count - 4));
        throw Issue.wait;
      }
      throw Issue.auth;
    }
    await prefs.setInt('failures', 0);
  }

  void _unlockVerified() {
    if (_backgrounded) return;
    locked = false;
    notifyListeners();
    checkDue();
  }

  Future<void> copy(Account item) => _copy(item, () => !locked);

  Future<void> _copy(Account item, bool Function() allowed) async {
    if (!allowed()) return;
    final code = await secrets.code(
      item,
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    if (!allowed()) return;
    await Clipboard.setData(ClipboardData(text: code));
    _clear?.cancel();
    _copied = clearClipboard ? code : null;
    _expires = clearClipboard
        ? DateTime.now().add(const Duration(seconds: 45))
        : null;
    if (clearClipboard) {
      _clear = Timer(const Duration(seconds: 45), _clearExpired);
    }
    await db.countCopy(item.id);
    items = await db.load();
    notifyListeners();
  }

  Future<void> _clearExpired() async {
    if (_expires == null || _expires!.isAfter(DateTime.now())) return;
    final current = _copied;
    try {
      final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
      if (current != _copied || text == null) return;
      if (text == current) {
        await Clipboard.setData(const ClipboardData(text: ''));
      }
      _copied = null;
      _expires = null;
    } on PlatformException {
      // Android can deny clipboard access until the activity resumes.
    }
  }

  Future<void> skip() async {
    nudge = false;
    await set('nudged', true);
  }

  Future<void> save(Account item) async {
    final first = items.isEmpty;
    await db.save(item);
    await _changed(first);
  }

  Future<void> remove(String id) async {
    await db.remove(id);
    await _changed(false);
  }

  Future<void> _changed(bool first) async {
    items = await db.load();
    if (items.isNotEmpty && setupStep < setupComplete) {
      await prefs.setInt('setupStep', setupComplete);
    }
    if (first &&
        items.isNotEmpty &&
        !(prefs.getBool('nudged') ?? false) &&
        gate == Gate.off) {
      nudge = true;
      await prefs.setBool('nudged', true);
    }
    await prefs.setBool('dirty', true);
    notifyListeners();
    checkDue();
  }

  void checkDue() {
    if (locked || busy || path.isEmpty) return;
    final today = DateTime.now();
    final prev = DateTime.fromMillisecondsSinceEpoch(last);
    final due =
        policy == Policy.daily &&
        (today.year != prev.year ||
            today.month != prev.month ||
            today.day != prev.day);
    if (due || (policy == Policy.changes && prefs.getBool('dirty') == true)) {
      unawaited(backup().catchError((Object _) {}));
    }
  }

  Future<void> backup({String? directory, String? password}) async {
    if (busy || locked) throw Issue.file;
    busy = true;
    notifyListeners();
    final dir = directory ?? path;
    final snapshot = items;
    try {
      final pass = password ?? await safe.read('backup.password');
      if (pass == null || dir.isEmpty) throw Issue.file;
      final data = await secrets.export(snapshot, pass);
      final now = DateTime.now();
      final file =
          'Vaultra-${now.toUtc().toIso8601String().replaceAll(':', '-')}.vaultra';
      await Device.write(dir, file, data);
      if (password != null) await safe.write('backup.password', password);
      await prefs.setString('dir', dir);
      await prefs.setString('lastPath', dir);
      await prefs.setInt('last', now.millisecondsSinceEpoch);
      await prefs.setInt('bytes', data.length);
      if (identical(items, snapshot)) await prefs.setBool('dirty', false);
      backupFailed = false;
    } catch (_) {
      backupFailed = true;
      throw Issue.file;
    } finally {
      busy = false;
      await prefs.setBool('backupFailed', backupFailed);
      notifyListeners();
    }
    checkDue();
  }

  Future<void> importAccounts(
    List<Account> accounts, {
    required bool replace,
  }) async {
    if (accounts.isEmpty) throw Issue.damaged;
    await _restore(() async => accounts, replace);
  }

  Future<void> restore(Uint8List file, String password, bool replace) =>
      _restore(() => secrets.import(file, password), replace);

  Future<void> _restore(
    Future<List<Account>> Function() read,
    bool replace,
  ) async {
    if (busy || locked) throw Issue.file;
    busy = true;
    notifyListeners();
    try {
      final decoded = await read();
      if (locked) throw Issue.auth;
      final first = items.isEmpty;
      await db.restore(decoded, replace: replace);
      await _changed(first);
    } finally {
      busy = false;
      notifyListeners();
    }
    checkDue();
  }

  @override
  void dispose() {
    _disposed = true;
    _endDialogReturn();
    Device.channel.setMethodCallHandler(null);
    WidgetsBinding.instance.removeObserver(this);
    _daily?.cancel();
    _clear?.cancel();
    super.dispose();
  }
}
