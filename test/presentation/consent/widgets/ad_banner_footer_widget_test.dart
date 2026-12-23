import 'package:calculator_05122025/domain/result.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_load_status.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:calculator_05122025/presentation/consent/widgets/ad_banner_footer_widget.dart';
import 'package:calculator_05122025/presentation/consent/widgets/banner_ad_widget.dart';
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

  setUp(() {
    mockRepository = MockAdConsentRepository();
    mockAdsGateway = MockAdsGateway();
  });

  AdConsentViewModel buildViewModel({bool isPlatformSupported = true}) {
    if (!isPlatformSupported) {
      mockAdsGateway = MockAdsGateway(isSupported: false);
    }
    return AdConsentViewModel(
      repository: mockRepository,
      adsGateway: mockAdsGateway,
      logger: MockAppLogger(),
    );
  }

  Widget buildTestWidget(AdConsentViewModel viewModel) {
    return L10nTestApp(
      child: Scaffold(body: AdBannerFooterWidget(viewModel: viewModel)),
    );
  }

  void returnToApp(WidgetTester tester) {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  group('AdBannerFooterWidget', () {
    testWidgets('mostra o banner quando o SDK inicia', (tester) async {
      mockAdsGateway.initializeResult = Result.success(true);
      final viewModel = buildViewModel();
      await tester.runAsync(() => viewModel.submitUserChoice(true));
      await tester.pumpWidget(buildTestWidget(viewModel));
      await tester.pump();

      expect(find.byType(BannerAdWidget), findsOneWidget);
    });

    testWidgets('não mostra o banner quando o SDK falha', (tester) async {
      final viewModel = buildViewModel();
      await tester.runAsync(() => viewModel.submitUserChoice(true));
      await tester.pumpWidget(buildTestWidget(viewModel));
      await tester.pump();

      expect(find.byType(BannerAdWidget), findsNothing);
      expect(tester.getSize(find.byType(AdBannerFooterWidget)).height, 0);
    });

    testWidgets('tenta iniciar o SDK de novo ao voltar para o app', (
      tester,
    ) async {
      final viewModel = buildViewModel();
      await tester.runAsync(() => viewModel.submitUserChoice(true));
      await tester.pumpWidget(buildTestWidget(viewModel));

      mockAdsGateway.initializeResult = Result.success(true);
      await tester.runAsync(() async {
        returnToApp(tester);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();

      expect(viewModel.state.loadStatus, AdConsentLoadStatus.ready);
      expect(find.byType(BannerAdWidget), findsOneWidget);
    });

    testWidgets('fica vazio em plataforma sem anúncios', (tester) async {
      final viewModel = buildViewModel(isPlatformSupported: false);
      await tester.pumpWidget(buildTestWidget(viewModel));

      expect(tester.getSize(find.byType(AdBannerFooterWidget)).height, 0);
    });
  });
}
