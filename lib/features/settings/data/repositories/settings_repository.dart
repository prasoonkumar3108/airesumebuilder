import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  final SharedPreferences _prefs;

  static const String _keyApiKey = 'gemini_api_key';
  static const String _keyThemeMode = 'app_theme_mode';
  static const String _keyFontSize = 'app_font_size';
  static const String _keyLanguage = 'app_language';
  static const String _keyDefaultTemplate = 'app_default_template';

  SettingsRepository(this._prefs);

  String getApiKey() {
    return _prefs.getString(_keyApiKey) ?? '';
  }

  Future<void> setApiKey(String key) async {
    await _prefs.setString(_keyApiKey, key);
  }

  ThemeMode getThemeMode() {
    final mode = _prefs.getString(_keyThemeMode);
    if (mode == 'light') return ThemeMode.light;
    if (mode == 'dark') return ThemeMode.dark;
    return ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setString(_keyThemeMode, mode.name);
  }

  double getFontSize() {
    return _prefs.getDouble(_keyFontSize) ?? 14.0;
  }

  Future<void> setFontSize(double size) async {
    await _prefs.setDouble(_keyFontSize, size);
  }

  String getLanguage() {
    return _prefs.getString(_keyLanguage) ?? 'en';
  }

  Future<void> setLanguage(String lang) async {
    await _prefs.setString(_keyLanguage, lang);
  }

  String getDefaultTemplate() {
    return _prefs.getString(_keyDefaultTemplate) ?? 'Modern';
  }

  Future<void> setDefaultTemplate(String template) async {
    await _prefs.setString(_keyDefaultTemplate, template);
  }
}
