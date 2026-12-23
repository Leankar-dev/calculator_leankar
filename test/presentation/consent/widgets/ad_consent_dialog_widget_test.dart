import 'dart:async';

import 'package:calculator_05122025/domain/result.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:calculator_05122025/presentation/consent/widgets/ad_consent_dialog_widget.dart';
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

    testWidgets('exibe o corpo do diálogo', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(
        find.text(
          'Este app exibe anúncios para manter-se gratuito. Você pode escolher suas preferências de privacidade.',
        ),
        findsOneWidget,
      );
    });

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
