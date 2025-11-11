// theme_cache.dart
import 'dart:convert';
import 'package:fan_app_base/src/domain/models/theme_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCache {
  static const _k = 'app_theme_config_v1';

  Future<ThemeConfig?> read() async {
    final sp = await SharedPreferences.getInstance();
    final s = sp.getString(_k);
    if (s == null) return null;
    try {
      return ThemeConfig.fromJson(jsonDecode(s) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> write(ThemeConfig cfg) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_k, jsonEncode(cfg.toJson()));
  }
}
