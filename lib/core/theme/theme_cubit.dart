import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// نهار/ليل — نفس فكرة LocaleCubit: بيتحفظ في SharedPreferences.
class ThemeCubit extends Cubit<ThemeMode> {
  static const _key = 'app_theme_mode';
  static const fallback = ThemeMode.light;

  final SharedPreferences _prefs;

  ThemeCubit(this._prefs) : super(_readSaved(_prefs));

  static ThemeMode _readSaved(SharedPreferences prefs) =>
      switch (prefs.getString(_key)) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => fallback,
      };

  Future<void> setMode(ThemeMode mode) async {
    if (mode == state) return;
    await _prefs.setString(_key, mode == ThemeMode.dark ? 'dark' : 'light');
    emit(mode);
  }

  Future<void> toggle() =>
      setMode(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
}
