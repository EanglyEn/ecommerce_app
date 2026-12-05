import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ecommerce_app/core/app.dart';
import 'core/storage/preferences_provider.dart';
import 'features/settings/provider/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();

  final savedTheme = prefs.getString('theme_mode');
  final savedLanguage = prefs.getString('language_code');

  runApp(
    ProviderScope(
      overrides: [
        preferencesProvider.overrideWithValue(prefs),
        themeModeProvider.overrideWith(
          (ref) => ThemeModeNotifier(initial: _parseThemeMode(savedTheme)),
        ),
        localeProvider.overrideWith(
          (ref) => LocaleNotifier(
            initial: savedLanguage != null
                ? Locale(savedLanguage)
                : const Locale('en'),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

ThemeMode _parseThemeMode(String? value) {
  switch (value) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}
