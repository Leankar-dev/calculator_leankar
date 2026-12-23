import 'package:calculator_05122025/domain/enums/theme_preference.dart';
import 'package:calculator_05122025/domain/repositories/settings_repository.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class SharedPreferencesSettingsRepository implements SettingsRepository {
  const SharedPreferencesSettingsRepository();

  @override
  Future<ThemePreference?> loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final storedValue = prefs.getString(AppStrings.prefThemeModeKey);
    return storedValue == null ? null : _parseTheme(storedValue);
  }

  @override
  Future<void> saveThemePreference(ThemePreference preference) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      AppStrings.prefThemeModeKey,
      _serializeTheme(preference),
    );
  }

  @override
  Future<String?> loadLocaleCode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppStrings.prefLocaleKey);
  }

  @override
  Future<void> saveLocaleCode(String localeCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppStrings.prefLocaleKey, localeCode);
  }

  ThemePreference _parseTheme(String value) => switch (value) {
    AppStrings.themeModeSerialLight => ThemePreference.light,
    AppStrings.themeModeSerialDark => ThemePreference.dark,
    _ => ThemePreference.system,
  };

  String _serializeTheme(ThemePreference preference) => switch (preference) {
    ThemePreference.light => AppStrings.themeModeSerialLight,
    ThemePreference.dark => AppStrings.themeModeSerialDark,
    ThemePreference.system => AppStrings.themeModeSerialSystem,
  };
}
