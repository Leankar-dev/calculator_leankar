import 'package:calculator_05122025/app/app_dependencies.dart';
import 'package:calculator_05122025/domain/enums/theme_preference.dart';
import 'package:calculator_05122025/presentation/consent/widgets/ad_consent_settings_widget.dart';
import 'package:calculator_05122025/presentation/settings/settings_page.dart';
import 'package:calculator_05122025/presentation/settings/widgets/app_info_card_widget.dart';
import 'package:calculator_05122025/presentation/settings/widgets/language_selector_widget.dart';
import 'package:calculator_05122025/presentation/settings/widgets/theme_selector_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/widgets/privacy_policy_link_widget.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../helpers/app_dependencies_factory.dart';
import '../../helpers/l10n_test_app.dart';
import '../../mocks/mock_ads_gateway.dart';
import '../../mocks/mock_settings_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDependencies dependencies;

  setUp(() async {
    PackageInfo.setMockInitialValues(
      appName: 'Test',
      packageName: 'com.test',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    dependencies = buildTestDependencies(
      settingsRepository: MockSettingsRepository(
        themePreference: ThemePreference.system,
      ),
    );
    await dependencies.settings.loadSettings();
  });

  Widget buildTestWidget() {
    return L10nTestApp(
      dependencies: dependencies,
      child: const SettingsPage(),
    );
  }

  group('SettingsPage', () {
    testWidgets('deve carregar sem erros e exibir widgets principais', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(ThemeSelectorWidget), findsOneWidget);
      expect(find.byType(LanguageSelectorWidget), findsOneWidget);
      expect(find.byType(AppInfoCardWidget), findsOneWidget);
    });

    testWidgets('logo preenche todo o espaço reservado', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final logo = find.image(const AssetImage(AppStrings.logoAssetPath));
      final tile = find.ancestor(of: logo, matching: find.byType(Neumorphic));

      expect(
        tester.getSize(logo),
        const Size(AppSizes.settingsLogoWidth, AppSizes.settingsLogoHeight),
      );
      expect(tester.getSize(tile.first), tester.getSize(logo));
    });

    testWidgets('deve exibir título Configurações na AppBar', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Configurações'), findsOneWidget);
    });

    testWidgets('deve exibir segmento Sistema selecionado por padrão', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final button = tester.widget<SegmentedButton<ThemeMode>>(
        find.byType(SegmentedButton<ThemeMode>),
      );
      expect(button.selected, {ThemeMode.system});
    });

    testWidgets('deve atualizar viewModel ao tocar em Claro', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.tap(find.text('Claro'));
      await tester.pump();

      expect(dependencies.settings.themeMode, ThemeMode.light);
    });

    testWidgets('deve atualizar viewModel ao tocar em Escuro', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.tap(find.text('Escuro'));
      await tester.pump();

      expect(dependencies.settings.themeMode, ThemeMode.dark);
    });

    testWidgets('deve exibir label IDIOMA para seletor de idioma', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(
        find.text('IDIOMA'),
        findsOneWidget,
      );
    });

    testWidgets('exibe o link da política mesmo sem suporte a anúncios', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.byType(AdConsentSettingsWidget), findsNothing);
      expect(find.byType(PrivacyPolicyLinkWidget), findsOneWidget);
    });

    testWidgets('exibe a escolha de anúncios só onde há suporte', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.byType(AdConsentSettingsWidget), findsNothing);

      await tester.pumpWidget(const SizedBox());
      dependencies = buildTestDependencies(adsGateway: MockAdsGateway());
      await tester.pumpWidget(buildTestWidget());
      expect(find.byType(AdConsentSettingsWidget), findsOneWidget);
    });
  });
}
