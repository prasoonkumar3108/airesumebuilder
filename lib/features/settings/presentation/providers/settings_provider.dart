import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/repositories/settings_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize SharedPreferences in main.dart first');
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SettingsRepository(prefs);
});

class SettingsState {
  final String apiKey;
  final ThemeMode themeMode;
  final double fontSize;
  final String language;
  final String defaultTemplate;

  SettingsState({
    required this.apiKey,
    required this.themeMode,
    required this.fontSize,
    required this.language,
    required this.defaultTemplate,
  });

  SettingsState copyWith({
    String? apiKey,
    ThemeMode? themeMode,
    double? fontSize,
    String? language,
    String? defaultTemplate,
  }) {
    return SettingsState(
      apiKey: apiKey ?? this.apiKey,
      themeMode: themeMode ?? this.themeMode,
      fontSize: fontSize ?? this.fontSize,
      language: language ?? this.language,
      defaultTemplate: defaultTemplate ?? this.defaultTemplate,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final SettingsRepository _repository;

  SettingsNotifier(this._repository)
      : super(SettingsState(
          apiKey: _repository.getApiKey(),
          themeMode: _repository.getThemeMode(),
          fontSize: _repository.getFontSize(),
          language: _repository.getLanguage(),
          defaultTemplate: _repository.getDefaultTemplate(),
        ));

  Future<void> setApiKey(String key) async {
    await _repository.setApiKey(key);
    state = state.copyWith(apiKey: key);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _repository.setThemeMode(mode);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setFontSize(double size) async {
    await _repository.setFontSize(size);
    state = state.copyWith(fontSize: size);
  }

  Future<void> setLanguage(String lang) async {
    await _repository.setLanguage(lang);
    state = state.copyWith(language: lang);
  }

  Future<void> setDefaultTemplate(String template) async {
    await _repository.setDefaultTemplate(template);
    state = state.copyWith(defaultTemplate: template);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return SettingsNotifier(repo);
});
