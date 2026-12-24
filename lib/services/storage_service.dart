import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract class FocusStorage {
  Future<Map<String, dynamic>?> readState();
  Future<void> writeState(Map<String, dynamic> data);
}

class SharedPreferencesFocusStorage implements FocusStorage {
  SharedPreferencesFocusStorage(this._prefs);

  static const String _storageKey = 'focusflow_state_v1';
  final SharedPreferences _prefs;

  static Future<SharedPreferencesFocusStorage> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SharedPreferencesFocusStorage(prefs);
  }

  @override
  Future<Map<String, dynamic>?> readState() async {
    final raw = _prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeState(Map<String, dynamic> data) async {
    await _prefs.setString(_storageKey, jsonEncode(data));
  }
}

class InMemoryFocusStorage implements FocusStorage {
  Map<String, dynamic>? _snapshot;

  @override
  Future<Map<String, dynamic>?> readState() async {
    if (_snapshot == null) return null;
    return jsonDecode(jsonEncode(_snapshot)) as Map<String, dynamic>;
  }

  @override
  Future<void> writeState(Map<String, dynamic> data) async {
    _snapshot = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
  }
}
