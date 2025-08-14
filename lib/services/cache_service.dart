import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static Future<void> setJson(String key, Map<String, dynamic> value) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(key, jsonEncode(value));
  }

  static Future<Map<String, dynamic>?> getJson(String key) async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
