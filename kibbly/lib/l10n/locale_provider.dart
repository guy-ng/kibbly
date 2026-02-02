import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kLocaleKey = 'kibbly_locale';

/// Supported locales
const supportedLocales = [
  Locale('en'),
  Locale('he'),
];

/// Provider for the current locale. Persisted via SharedPreferences.
final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  return LocaleNotifier();
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(_defaultLocale()) {
    _loadSaved();
  }

  /// Determine default locale from device, fallback to English
  static Locale _defaultLocale() {
    try {
      final deviceLang = Platform.localeName.split('_').first;
      if (deviceLang == 'he' || deviceLang == 'iw') {
        return const Locale('he');
      }
    } catch (_) {}
    return const Locale('en');
  }

  Future<void> _loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_kLocaleKey);
      if (saved != null) {
        final locale = Locale(saved);
        if (supportedLocales.contains(locale)) {
          state = locale;
        }
      }
    } catch (_) {}
  }

  Future<void> setLocale(Locale locale) async {
    if (!supportedLocales.contains(locale)) return;
    state = locale;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kLocaleKey, locale.languageCode);
    } catch (_) {}
  }

  void toggleLanguage() {
    final next = state.languageCode == 'he'
        ? const Locale('en')
        : const Locale('he');
    setLocale(next);
  }

  bool get isHebrew => state.languageCode == 'he';
  bool get isEnglish => state.languageCode == 'en';
}
