import 'package:calculator_05122025/domain/enums/theme_preference.dart';
import 'package:calculator_05122025/presentation/settings/settings_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../mocks/mock_settings_repository.dart';

void main() {
  late MockSettingsRepository repository;
  late SettingsViewModel viewModel;

  setUp(() async {
    repository = MockSettingsRepository();
    viewModel = SettingsViewModel(repository: repository);
    await viewModel.loadSettings();
  });

  group('SettingsViewModel', () {
    group('themeMode inicial', () {
      test('deve ser ThemeMode.light em instalação nova', () {
        expect(viewModel.themeMode, ThemeMode.light);
      });
    });

    group('locale inicial', () {
      test('deve ser pt_BR por padrão', () {
        expect(viewModel.locale, const Locale('pt', 'BR'));
      });
    });

    group('setThemeMode', () {
      test(
        'deve atualizar themeMode para dark e notificar listeners',
        () async {
          int notifyCount = 0;
          void listener() => notifyCount++;
          viewModel.addListener(listener);

          await viewModel.setThemeMode(ThemeMode.dark);

          viewModel.removeListener(listener);
          expect(viewModel.themeMode, ThemeMode.dark);
          expect(repository.themePreference, ThemePreference.dark);
          expect(notifyCount, 1);
        },
      );

      test('deve atualizar themeMode para system', () async {
        await viewModel.setThemeMode(ThemeMode.system);

        expect(viewModel.themeMode, ThemeMode.system);
      });

      test(
        'não deve chamar notifyListeners quando valor é igual ao atual',
        () async {
          int notifyCount = 0;
          void listener() => notifyCount++;
          viewModel.addListener(listener);

          await viewModel.setThemeMode(ThemeMode.light);

          viewModel.removeListener(listener);
          expect(notifyCount, 0);
        },
      );
    });

    group('setLocale', () {
      test('deve atualizar locale para en e notificar listeners', () async {
        int notifyCount = 0;
        void listener() => notifyCount++;
        viewModel.addListener(listener);

        await viewModel.setLocale(const Locale('en'));

        viewModel.removeListener(listener);
        expect(viewModel.locale, const Locale('en'));
        expect(repository.localeCode, 'en');
        expect(notifyCount, 1);
      });

      test('deve atualizar locale para fr', () async {
        await viewModel.setLocale(const Locale('fr'));

        expect(viewModel.locale, const Locale('fr'));
      });

      test(
        'não deve chamar notifyListeners quando locale é igual ao atual',
        () async {
          int notifyCount = 0;
          void listener() => notifyCount++;
          viewModel.addListener(listener);

          await viewModel.setLocale(const Locale('pt', 'BR'));

          viewModel.removeListener(listener);
          expect(notifyCount, 0);
        },
      );
    });

    group('tema na instalação nova', () {
      test('deve persistir o tema claro como padrão', () async {
        repository = MockSettingsRepository();
        viewModel = SettingsViewModel(repository: repository);

        await viewModel.loadSettings();

        expect(repository.themePreference, ThemePreference.light);
      });
    });

    group('tema escolhido pelo usuário é preservado entre execuções', () {
      test('deve manter o tema escuro salvo', () async {
        repository = MockSettingsRepository(
          themePreference: ThemePreference.dark,
        );
        viewModel = SettingsViewModel(repository: repository);

        await viewModel.loadSettings();

        expect(viewModel.themeMode, ThemeMode.dark);
      });

      test("deve interpretar 'light' como ThemeMode.light", () async {
        repository = MockSettingsRepository(
          themePreference: ThemePreference.light,
        );
        viewModel = SettingsViewModel(repository: repository);

        await viewModel.loadSettings();

        expect(viewModel.themeMode, ThemeMode.light);
      });

      test("deve interpretar 'system' como ThemeMode.system", () async {
        repository = MockSettingsRepository(
          themePreference: ThemePreference.system,
        );
        viewModel = SettingsViewModel(repository: repository);

        await viewModel.loadSettings();

        expect(viewModel.themeMode, ThemeMode.system);
      });
    });

    group('locale salvo via loadSettings', () {
      test("deve interpretar 'en' como Locale('en')", () async {
        repository = MockSettingsRepository(localeCode: 'en');
        viewModel = SettingsViewModel(repository: repository);
        await viewModel.loadSettings();

        expect(viewModel.locale, const Locale('en'));
      });

      test("deve interpretar 'es' como Locale('es')", () async {
        repository = MockSettingsRepository(localeCode: 'es');
        viewModel = SettingsViewModel(repository: repository);
        await viewModel.loadSettings();

        expect(viewModel.locale, const Locale('es'));
      });

      test("deve interpretar 'it' como Locale('it')", () async {
        repository = MockSettingsRepository(localeCode: 'it');
        viewModel = SettingsViewModel(repository: repository);
        await viewModel.loadSettings();

        expect(viewModel.locale, const Locale('it'));
      });

      test("deve interpretar 'fr' como Locale('fr')", () async {
        repository = MockSettingsRepository(localeCode: 'fr');
        viewModel = SettingsViewModel(repository: repository);
        await viewModel.loadSettings();

        expect(viewModel.locale, const Locale('fr'));
      });

      test("deve interpretar 'pt_BR' como Locale('pt', 'BR')", () async {
        repository = MockSettingsRepository(localeCode: 'pt_BR');
        viewModel = SettingsViewModel(repository: repository);
        await viewModel.loadSettings(
          deviceLocale: const Locale('en'),
        );

        expect(viewModel.locale, const Locale('pt', 'BR'));
      });

      test('deve retornar pt_BR para valor desconhecido', () async {
        repository = MockSettingsRepository(localeCode: 'invalid');
        viewModel = SettingsViewModel(repository: repository);
        await viewModel.loadSettings();

        expect(viewModel.locale, const Locale('pt', 'BR'));
      });

      test(
        'deve priorizar o locale salvo sobre o idioma do aparelho',
        () async {
          repository = MockSettingsRepository(localeCode: 'fr');
          viewModel = SettingsViewModel(repository: repository);
          await viewModel.loadSettings(
            deviceLocale: const Locale('es'),
          );

          expect(viewModel.locale, const Locale('fr'));
        },
      );
    });

    group('locale a partir do idioma do aparelho (primeira execução)', () {
      test(
        'deve usar pt_BR quando nenhum idioma do aparelho é informado',
        () async {
          repository = MockSettingsRepository();
          viewModel = SettingsViewModel(repository: repository);
          await viewModel.loadSettings();

          expect(viewModel.locale, const Locale('pt', 'BR'));
        },
      );

      test('deve usar o idioma do aparelho quando é suportado', () async {
        repository = MockSettingsRepository();
        viewModel = SettingsViewModel(repository: repository);
        await viewModel.loadSettings(
          deviceLocale: const Locale('it', 'IT'),
        );

        expect(viewModel.locale, const Locale('it'));
      });

      test('deve mapear qualquer variante de português para pt_BR', () async {
        repository = MockSettingsRepository();
        viewModel = SettingsViewModel(repository: repository);
        await viewModel.loadSettings(
          deviceLocale: const Locale('pt', 'PT'),
        );

        expect(viewModel.locale, const Locale('pt', 'BR'));
      });

      test(
        'deve usar pt_BR quando o idioma do aparelho não é suportado',
        () async {
          repository = MockSettingsRepository();
          viewModel = SettingsViewModel(repository: repository);
          await viewModel.loadSettings(
            deviceLocale: const Locale('de', 'DE'),
          );

          expect(viewModel.locale, const Locale('pt', 'BR'));
        },
      );
    });
  });
}
