import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Offline-first JSON persistence backed by SharedPreferences across
/// Android, iOS, and Web, with serialized write ordering so rapid mutations
/// never overwrite newer snapshots with older ones.
class LocalStorageService {
  static const _stateKey = 'tide_fold_app_state_v1';
  Future<void> _writeChain = Future<void>.value();

  Future<Map<String, dynamic>?> loadSnapshot() async {
    await _writeChain;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_stateKey);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSnapshot(Map<String, dynamic> data) {
    final encoded = jsonEncode(data);
    _writeChain = _writeChain.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_stateKey, encoded);
      } catch (_) {
        // Ignore persistence failures on restricted sandboxes.
      }
    });
    return _writeChain;
  }

  Future<void> flush() => _writeChain;

  Future<void> clearSnapshot() {
    _writeChain = _writeChain.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_stateKey);
      } catch (_) {}
    });
    return _writeChain;
  }
}
