import 'package:calculator_05122025/domain/enums/theme_preference.dart';

abstract interface class SettingsRepository {
  Future<ThemePreference?> loadThemePreference();

  Future<void> saveThemePreference(ThemePreference preference);

  Future<String?> loadLocaleCode();

  Future<void> saveLocaleCode(String localeCode);
}
