import 'package:calculator_05122025/presentation/settings/settings_view_model.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_languages.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppLanguages', () {
    test('o idioma padrão é o primeiro da lista', () {
      expect(AppLanguages.options.first.locale, AppLanguages.defaultLocale);
      expect(AppLanguages.defaultLocale, const Locale('pt', 'BR'));
    });

    test('oferece os cinco idiomas selecionáveis', () {
      expect(
        AppLanguages.locales,
        const [
          Locale('pt', 'BR'),
          Locale('en'),
          Locale('es'),
          Locale('it'),
          Locale('fr'),
        ],
      );
    });

    test('o SettingsViewModel usa a mesma lista de idiomas', () {
      expect(SettingsViewModel.supportedLocales, AppLanguages.locales);
      expect(SettingsViewModel.defaultLocale, AppLanguages.defaultLocale);
    });

    test('cada idioma tem bandeira e nome nativo únicos e não vazios', () {
      final flags = AppLanguages.options.map((option) => option.flagEmoji);
      final names = AppLanguages.options.map((option) => option.nativeName);

      expect(flags.every((flag) => flag.isNotEmpty), isTrue);
      expect(names.every((name) => name.isNotEmpty), isTrue);
      expect(flags.toSet().length, AppLanguages.options.length);
      expect(names.toSet().length, AppLanguages.options.length);
    });
  });
}
