import 'package:calculator_05122025/data/repositories/shared_preferences_settings_repository.dart';
import 'package:calculator_05122025/domain/enums/theme_preference.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const repository = SharedPreferencesSettingsRepository();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('sem dados salvos devolve null', () async {
    expect(await repository.loadThemePreference(), isNull);
    expect(await repository.loadLocaleCode(), isNull);
  });

  test('lê o que as versões publicadas gravaram', () async {
    const savedThemes = {
      'light': ThemePreference.light,
      'dark': ThemePreference.dark,
      'system': ThemePreference.system,
      'invalid': ThemePreference.system,
    };
    for (final MapEntry(key: saved, value: expected) in savedThemes.entries) {
      SharedPreferences.setMockInitialValues({
        'theme_mode': saved,
        'locale': 'pt_BR',
        'last_app_build_number': '0',
      });

      expect(await repository.loadThemePreference(), expected);
      expect(await repository.loadLocaleCode(), 'pt_BR');
    }
  });

  test('grava nas mesmas chaves e no mesmo formato', () async {
    final prefs = await SharedPreferences.getInstance();
    for (final preference in ThemePreference.values) {
      await repository.saveThemePreference(preference);
      expect(prefs.getString('theme_mode'), preference.name);
    }

    await repository.saveLocaleCode('fr');
    expect(prefs.getString('locale'), 'fr');
  });
}
