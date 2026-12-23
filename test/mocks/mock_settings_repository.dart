import 'package:calculator_05122025/domain/enums/theme_preference.dart';
import 'package:calculator_05122025/domain/repositories/settings_repository.dart';

class MockSettingsRepository implements SettingsRepository {
  MockSettingsRepository({this.themePreference, this.localeCode});

  ThemePreference? themePreference;
  String? localeCode;

  @override
  Future<ThemePreference?> loadThemePreference() async => themePreference;

  @override
  Future<void> saveThemePreference(ThemePreference preference) async {
    themePreference = preference;
  }

  @override
  Future<String?> loadLocaleCode() async => localeCode;

  @override
  Future<void> saveLocaleCode(String localeCode) async {
    this.localeCode = localeCode;
  }
}
