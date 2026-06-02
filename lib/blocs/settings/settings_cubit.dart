import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final String language;

  const SettingsState({
    this.themeMode = ThemeMode.system,
    this.language = 'en',
  });

  SettingsState copyWith({ThemeMode? themeMode, String? language}) => SettingsState(
        themeMode: themeMode ?? this.themeMode,
        language: language ?? this.language,
      );

  @override
  List<Object?> get props => [themeMode, language];
}

class SettingsCubit extends Cubit<SettingsState> {
  final SharedPreferences _prefs;

  static const _kThemeMode = 'theme_mode';
  static const _kLanguage = 'language';

  SettingsCubit(this._prefs) : super(const SettingsState()) {
    _load();
  }

  void _load() {
    final modeIndex = _prefs.getInt(_kThemeMode) ?? 0;
    final lang = _prefs.getString(_kLanguage) ?? 'en';
    emit(SettingsState(
      themeMode: ThemeMode.values[modeIndex.clamp(0, ThemeMode.values.length - 1)],
      language: lang,
    ));
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setInt(_kThemeMode, mode.index);
    emit(state.copyWith(themeMode: mode));
  }

  Future<void> setLanguage(String lang) async {
    await _prefs.setString(_kLanguage, lang);
    emit(state.copyWith(language: lang));
  }
}
