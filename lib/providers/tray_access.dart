part of 'global_state.dart';

// A grant lives for exactly one opening. It has no operation that unlocks the
// main vault. No credential, secret or verifier is sent to the quick view.
class TrayAccess {
  TrayAccess(GlobalState state)
    : _state = state,
      _epoch = state.epoch,
      _gate = state.gate,
      _wasLocked = state.locked,
      _withoutAuth = state.trayWithoutAuth,
      _granted =
          state.gate == Gate.off ||
          (!state.locked && state.foreground) ||
          state.trayWithoutAuth;

  static const trayKey = 'windowsTray',
      withoutAuthKey = 'windowsTrayWithoutAuth';
  final GlobalState _state;
  final int _epoch;
  final Gate _gate;
  final bool _wasLocked, _withoutAuth;
  bool _granted, _closed = false, _checking = false;

  bool get current =>
      !_closed &&
      !Device.mobileSecurity &&
      _state.prefs.getBool(trayKey) == true &&
      _state.setupStep == GlobalState.setupComplete &&
      _state.epoch == _epoch &&
      _state.gate == _gate &&
      _state.locked == _wasLocked &&
      _state.trayWithoutAuth == _withoutAuth;
  bool get granted => current && _granted;
  void close() => _closed = true;

  Future<void> verify(
    String input,
    Strings labels, {
    required bool hello,
  }) async {
    if (!current || _granted || _checking) throw Issue.auth;
    _checking = true;
    try {
      if (hello) {
        if (_gate != Gate.biometric || _state._promptActive) throw Issue.bio;
        _state._promptActive = true;
        try {
          if (!await _state.prompt(labels, deviceCredential: false)) {
            throw Issue.bio;
          }
        } catch (_) {
          throw Issue.bio;
        } finally {
          _state._promptActive = false;
        }
      } else {
        final method = _gate == Gate.biometric ? _state.fallback : _gate;
        if (method != Gate.pin ||
            input.length != _state.pinLength ||
            !RegExp(r'^[0-9]{4,12}$').hasMatch(input)) {
          throw Issue.auth;
        }
        await _state._checkCredential(input);
      }
      if (!current) throw Issue.auth;
      _granted = true;
    } finally {
      _checking = false;
    }
  }

  Iterable<Account> get favorites => granted ? _state.favorites() : const [];
  Account? _find(String id) => favorites.where((a) => a.id == id).firstOrNull;

  Future<String?> code(String id) async {
    final item = _find(id);
    if (item == null) return null;
    final code = await _state.secrets.code(
      item,
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
    return _find(id)?.sealedKey == item.sealedKey ? code : null;
  }

  Future<bool> copy(String id) async {
    final item = _find(id);
    if (item == null) return false;
    bool allowed() => _find(id)?.sealedKey == item.sealedKey;
    await _state._copy(item, allowed);
    return allowed();
  }
}
