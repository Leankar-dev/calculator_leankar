import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:calculator_05122025/presentation/consent/widgets/ad_consent_settings_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../../../helpers/l10n_test_app.dart';
import '../../../mocks/mock_ad_consent_repository.dart';
import '../../../mocks/mock_ads_gateway.dart';
import '../../../mocks/mock_app_logger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockAdsGateway mockAdsGateway;
  late MockAdConsentRepository mockRepository;
  late MockAppLogger mockLogger;
  late AdConsentViewModel viewModel;

  Future<void> createViewModel({bool? savedChoice}) async {
    mockRepository = MockAdConsentRepository(savedChoice: savedChoice);
    mockAdsGateway = MockAdsGateway();
    mockLogger = MockAppLogger();
    viewModel = AdConsentViewModel(
      repository: mockRepository,
      adsGateway: mockAdsGateway,
      logger: mockLogger,
    );
    await viewModel.loadPersistedConsent();
  }

  Widget buildTestWidget() {
    return L10nTestApp(
      child: Scaffold(body: AdConsentSettingsWidget(viewModel: viewModel)),
    );
  }

  Future<void> tapSwitch(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('ad_consent_switch')));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();
  }

  NeumorphicSwitch currentSwitch(WidgetTester tester) {
    return tester.widget<NeumorphicSwitch>(
      find.byKey(const ValueKey('ad_consent_switch')),
    );
  }

  group('AdConsentSettingsWidget', () {
    testWidgets('exibe cabeçalho, título e descrição', (tester) async {
      await createViewModel();
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('ANÚNCIOS'), findsOneWidget);
      expect(find.text('Exibir anúncios'), findsOneWidget);
      expect(
        find.text(
          'Os anúncios mantêm o app gratuito. Você pode alterar esta escolha a qualquer momento.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('o interruptor começa desligado sem consentimento', (
      tester,
    ) async {
      await createViewModel();
      await tester.pumpWidget(buildTestWidget());

      expect(currentSwitch(tester).value, isFalse);
    });

    testWidgets('o interruptor começa ligado com consentimento salvo', (
      tester,
    ) async {
      await createViewModel(savedChoice: true);
      await tester.pumpWidget(buildTestWidget());

      expect(currentSwitch(tester).value, isTrue);
    });

    testWidgets('ligar concede o consentimento e inicializa o SDK', (
      tester,
    ) async {
      await createViewModel();
      await tester.pumpWidget(buildTestWidget());

      await tapSwitch(tester);

      expect(viewModel.state.canRequestAds, isTrue);
      expect(mockAdsGateway.initializeCalled, isTrue);
      expect(currentSwitch(tester).value, isTrue);
      expect(mockRepository.savedChoice, isTrue);
    });

    testWidgets('desligar revoga o consentimento e persiste a escolha', (
      tester,
    ) async {
      await createViewModel(savedChoice: true);
      await tester.pumpWidget(buildTestWidget());

      await tapSwitch(tester);

      expect(viewModel.state.canRequestAds, isFalse);
      expect(currentSwitch(tester).value, isFalse);
      expect(mockRepository.savedChoice, isFalse);
    });
  });
}
