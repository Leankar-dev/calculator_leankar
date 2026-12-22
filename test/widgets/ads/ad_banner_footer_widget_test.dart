import 'package:calculator_05122025/controllers/ad_consent_controller.dart';
import 'package:calculator_05122025/utils/enums/ad_consent_load_status.dart';
import 'package:calculator_05122025/widgets/ads/ad_banner_footer_widget.dart';
import 'package:calculator_05122025/widgets/ads/banner_ad_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/l10n_test_app.dart';
import '../../helpers/level_play_configuration_factory.dart';
import '../../mocks/mock_level_play_ad_service.dart';
import '../../mocks/mock_logger_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockLevelPlayAdService mockLevelPlayAdService;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockLevelPlayAdService = MockLevelPlayAdService();
  });

  AdConsentController buildController({bool isPlatformSupported = true}) {
    return AdConsentController(
      levelPlayAdService: mockLevelPlayAdService,
      loggerService: MockLoggerService(),
      isPlatformSupported: isPlatformSupported,
    );
  }

  Widget buildTestWidget(AdConsentController controller) {
    return L10nTestApp(
      child: Scaffold(body: AdBannerFooterWidget(controller: controller)),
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
      mockLevelPlayAdService.initializeResult = buildLevelPlaySuccess();
      final controller = buildController();
      await tester.runAsync(() => controller.submitUserChoice(true));
      await tester.pumpWidget(buildTestWidget(controller));
      await tester.pump();

      expect(find.byType(BannerAdWidget), findsOneWidget);
    });

    testWidgets('não mostra o banner quando o SDK falha', (tester) async {
      final controller = buildController();
      await tester.runAsync(() => controller.submitUserChoice(true));
      await tester.pumpWidget(buildTestWidget(controller));
      await tester.pump();

      expect(find.byType(BannerAdWidget), findsNothing);
      expect(tester.getSize(find.byType(AdBannerFooterWidget)).height, 0);
    });

    testWidgets('tenta iniciar o SDK de novo ao voltar para o app', (
      tester,
    ) async {
      final controller = buildController();
      await tester.runAsync(() => controller.submitUserChoice(true));
      await tester.pumpWidget(buildTestWidget(controller));

      mockLevelPlayAdService.initializeResult = buildLevelPlaySuccess();
      await tester.runAsync(() async {
        returnToApp(tester);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();

      expect(controller.state.loadStatus, AdConsentLoadStatus.ready);
      expect(find.byType(BannerAdWidget), findsOneWidget);
    });

    testWidgets('fica vazio em plataforma sem anúncios', (tester) async {
      final controller = buildController(isPlatformSupported: false);
      await tester.pumpWidget(buildTestWidget(controller));

      expect(tester.getSize(find.byType(AdBannerFooterWidget)).height, 0);
    });
  });
}
