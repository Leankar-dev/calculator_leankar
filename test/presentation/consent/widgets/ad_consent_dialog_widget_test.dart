import 'dart:async';

import 'package:calculator_05122025/domain/result.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:calculator_05122025/presentation/consent/widgets/ad_consent_dialog_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_languages.dart';
import 'package:calculator_05122025/presentation/shared/widgets/privacy_policy_link_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../../../helpers/app_dependencies_factory.dart';
import '../../../helpers/l10n_test_app.dart';
import '../../../helpers/roboto_font_loader.dart';
import '../../../helpers/text_scaled_box.dart';
import '../../../mocks/mock_ad_consent_repository.dart';
import '../../../mocks/mock_ads_gateway.dart';
import '../../../mocks/mock_app_logger.dart';
import '../../../mocks/mock_link_gateway.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(RobotoFontLoader.load);

  late MockAdsGateway mockAdsGateway;
  late MockAdConsentRepository mockRepository;
  late MockAppLogger mockLogger;
  late AdConsentViewModel viewModel;

  setUp(() {
    mockRepository = MockAdConsentRepository();
    mockAdsGateway = MockAdsGateway();
    mockLogger = MockAppLogger();
    viewModel = AdConsentViewModel(
      repository: mockRepository,
      adsGateway: mockAdsGateway,
      logger: mockLogger,
    );
  });

  Widget buildTestWidget() {
    return L10nTestApp(
      child: Scaffold(
        body: AdConsentDialogWidget(viewModel: viewModel),
      ),
    );
  }

  group('AdConsentDialogWidget', () {
    testWidgets('exibe o título do diálogo', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Privacidade e Anúncios'), findsOneWidget);
    });

    testWidgets('informa quem coleta, quais dados e para quê', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      for (final detail in const [
        'Unity',
        'ID de publicidade',
        'endereço IP',
        'localização aproximada',
        'prevenção de fraudes',
        'Se recusar, nenhum anúncio aparece',
      ]) {
        expect(find.textContaining(detail), findsOneWidget);
      }
    });

    testWidgets('abre a política sem fechar nem registrar escolha', (
      WidgetTester tester,
    ) async {
      final links = MockLinkGateway();
      await tester.pumpWidget(
        L10nTestApp(
          dependencies: buildTestDependencies(links: links),
          child: Scaffold(body: AdConsentDialogWidget(viewModel: viewModel)),
        ),
      );

      await tester.tap(find.byType(PrivacyPolicyLinkWidget));
      await tester.pumpAndSettle();

      expect(links.openedUrls, hasLength(1));
      expect(find.byType(AdConsentDialogWidget), findsOneWidget);
      expect(mockRepository.savedChoice, isNull);
      expect(mockAdsGateway.initializeCalled, isFalse);
    });

    for (final locale in AppLanguages.locales) {
      for (final (size, textScale) in const [
        (Size(320, 568), 1.0),
        (Size(320, 568), 2.0),
        (Size(640, 320), 1.3),
      ]) {
        testWidgets('cabe em $size com texto $textScale em $locale', (
          WidgetTester tester,
        ) async {
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = size;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            L10nTestApp(
              locale: locale,
              child: Builder(
                builder: (context) => TextScaledBox(
                  textScale: textScale,
                  child: Scaffold(
                    body: AdConsentDialogWidget(viewModel: viewModel),
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          final buttons = find.byType(NeumorphicButton);
          expect(buttons.hitTestable(), findsNWidgets(2));
          await tester.ensureVisible(find.byType(PrivacyPolicyLinkWidget));
          await tester.pumpAndSettle();
          expect(
            find.byType(PrivacyPolicyLinkWidget).hitTestable(),
            findsOneWidget,
          );
        });
      }
    }

    testWidgets('exibe o botão de aceitar', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Aceitar'), findsOneWidget);
    });

    testWidgets('exibe o botão de recusar', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Recusar'), findsOneWidget);
    });

    testWidgets(
      'ao aceitar, grava preferência true e inicializa o serviço',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());

        await tester.tap(find.text('Aceitar'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(mockRepository.savedChoice, isTrue);
        expect(mockAdsGateway.initializeCalled, isTrue);
      },
    );

    testWidgets(
      'ao recusar, grava preferência false e não inicializa o serviço',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());

        await tester.tap(find.text('Recusar'));
        await tester.pump();
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();

        expect(mockRepository.savedChoice, isFalse);
        expect(mockAdsGateway.initializeCalled, isFalse);
      },
    );

    testWidgets('fecha o diálogo após a escolha', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        L10nTestApp(
          child: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => AdConsentDialogWidget(viewModel: viewModel),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.byType(AdConsentDialogWidget), findsOneWidget);

      await tester.tap(find.text('Aceitar'));
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AdConsentDialogWidget), findsNothing);
    });

    testWidgets('dois toques fecham só o diálogo, sem esperar o SDK', (
      WidgetTester tester,
    ) async {
      final pending = Completer<Result<bool>>();
      mockAdsGateway.pendingInitialization = pending;
      await tester.pumpWidget(
        L10nTestApp(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => Scaffold(
                    body: ElevatedButton(
                      onPressed: () => showDialog<void>(
                        context: context,
                        builder: (_) =>
                            AdConsentDialogWidget(viewModel: viewModel),
                      ),
                      child: const Text('abrir diálogo'),
                    ),
                  ),
                ),
              ),
              child: const Text('abrir página'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir página'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('abrir diálogo'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Aceitar'));
      await tester.pump(const Duration(milliseconds: 20));
      await tester.tap(find.text('Aceitar'), warnIfMissed: false);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AdConsentDialogWidget), findsNothing);
      expect(find.text('abrir diálogo'), findsOneWidget);
      expect(mockAdsGateway.initializeCallCount, 1);

      pending.complete(Result.success(true));
      await tester.pumpAndSettle();
      expect(find.text('abrir diálogo'), findsOneWidget);
    });

    testWidgets('não fecha com o botão voltar do sistema', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        L10nTestApp(
          child: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  barrierDismissible: false,
                  builder: (_) => AdConsentDialogWidget(viewModel: viewModel),
                ),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.byType(AdConsentDialogWidget), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(AdConsentDialogWidget), findsOneWidget);
    });
  });
}
