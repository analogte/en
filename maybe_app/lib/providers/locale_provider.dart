import 'package:flutter/material.dart';
import '../services/storage_service.dart';

/// Provider for locale/language state management
class LocaleProvider extends ChangeNotifier {
  final StorageService _storageService;

  Locale _locale = const Locale('en');

  static const List<Locale> supportedLocales = [
    Locale('en'), // English
    Locale('th'), // Thai
    // Add more languages here
  ];

  static const Map<String, String> localeNames = {
    'en': 'English',
    'th': 'ไทย',
  };

  LocaleProvider({required StorageService storageService})
      : _storageService = storageService;

  Locale get locale => _locale;
  String get localeName => localeNames[_locale.languageCode] ?? 'English';

  /// Initialize locale from storage
  Future<void> init() async {
    final savedLocale = _storageService.getLocale();
    if (savedLocale != null) {
      _locale = Locale(savedLocale);
    }
  }

  /// Change locale
  Future<void> setLocale(Locale locale) async {
    if (!supportedLocales.contains(locale)) return;

    _locale = locale;
    await _storageService.saveLocale(locale.languageCode);
    notifyListeners();
  }

  /// Change locale by language code
  Future<void> setLocaleByCode(String languageCode) async {
    await setLocale(Locale(languageCode));
  }
}
