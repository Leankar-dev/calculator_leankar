import 'dart:async';

import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/result.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_load_status.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_state.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../mocks/mock_ad_consent_repository.dart';
import '../../mocks/mock_ads_gateway.dart';
import '../../mocks/mock_app_logger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockAdsGateway mockAdsGateway;
  late MockAdConsentRepository mockRepository;
  late MockAppLogger mockLogger;

  AdConsentViewModel buildViewModel({bool isPlatformSupported = true}) {
    if (!isPlatformSupported) {
      mockAdsGateway = MockAdsGateway(isSupported: false);
    }
    return AdConsentViewModel(
      repository: mockRepository,
      adsGateway: mockAdsGateway,
      logger: mockLogger,
    );
  }

  setUp(() {
    mockRepository = MockAdConsentRepository();
    mockAdsGateway = MockAdsGateway()..initializeResult = Result.success(true);
    mockLogger = MockAppLogger();
  });

  group('AdConsentViewModel', () {
    group('Estado inicial', () {
      test('loadStatus deve ser initial', () {
        final viewModel = buildViewModel();
        expect(
          viewModel.state.loadStatus,
          equals(AdConsentLoadStatus.initial),
        );
      });

      test('canRequestAds deve ser false', () {
        final viewModel = buildViewModel();
        expect(viewModel.state.canRequestAds, isFalse);
      });

      test('errorMessage deve ser null', () {
        final viewModel = buildViewModel();
        expect(viewModel.state.errorMessage, isNull);
      });
    });

    group('initialize() sem preferência salva', () {
      test('define loadStatus como pendingUserChoice', () async {
        final viewModel = buildViewModel();
        await viewModel.initialize();
        expect(
          viewModel.state.loadStatus,
          equals(AdConsentLoadStatus.pendingUserChoice),
        );
      });

      test('mantém canRequestAds false', () async {
        final viewModel = buildViewModel();
        await viewModel.initialize();
        expect(viewModel.state.canRequestAds, isFalse);
      });

      test('não chama levelPlayAdService.initialize()', () async {
        final viewModel = buildViewModel();
        await viewModel.initialize();
        expect(mockAdsGateway.initializeCalled, isFalse);
      });

      test('passa por loadStatus.loading antes de pendingUserChoice', () async {
        final viewModel = buildViewModel();
        final statuses = <AdConsentLoadStatus>[];
        viewModel.addListener(() => statuses.add(viewModel.state.loadStatus));
        await viewModel.initialize();
        expect(statuses, contains(AdConsentLoadStatus.loading));
        expect(statuses, contains(AdConsentLoadStatus.pendingUserChoice));
      });
    });

    group('initialize() com preferência salva aceita', () {
      setUp(() {
        mockRepository.savedChoice = true;
      });

      test('define loadStatus como ready', () async {
        final viewModel = buildViewModel();
        await viewModel.initialize();
        expect(
          viewModel.state.loadStatus,
          equals(AdConsentLoadStatus.ready),
        );
      });

      test('define canRequestAds como true', () async {
        final viewModel = buildViewModel();
        await viewModel.initialize();
        expect(viewModel.state.canRequestAds, isTrue);
      });

      test('chama levelPlayAdService.initialize()', () async {
        final viewModel = buildViewModel();
        await viewModel.initialize();
        expect(mockAdsGateway.initializeCalled, isTrue);
      });
    });

    group('initialize() com preferência salva recusada', () {
      setUp(() {
        mockRepository.savedChoice = false;
      });

      test('define loadStatus como ready', () async {
        final viewModel = buildViewModel();
        await viewModel.initialize();
        expect(
          viewModel.state.loadStatus,
          equals(AdConsentLoadStatus.ready),
        );
      });

      test('mantém canRequestAds false', () async {
        final viewModel = buildViewModel();
        await viewModel.initialize();
        expect(viewModel.state.canRequestAds, isFalse);
      });

      test('não chama levelPlayAdService.initialize()', () async {
        final viewModel = buildViewModel();
        await viewModel.initialize();
        expect(mockAdsGateway.initializeCalled, isFalse);
      });
    });

    group('submitUserChoice()', () {
      test('aceitar grava preferência true e inicializa o serviço', () async {
        final viewModel = buildViewModel();
        await viewModel.submitUserChoice(true);

        expect(mockRepository.savedChoice, isTrue);
        expect(viewModel.state.canRequestAds, isTrue);
        expect(
          viewModel.state.loadStatus,
          equals(AdConsentLoadStatus.ready),
        );
        expect(mockAdsGateway.initializeCalled, isTrue);
      });

      test(
        'recusar grava preferência false e não inicializa o serviço',
        () async {
          final viewModel = buildViewModel();
          await viewModel.submitUserChoice(false);

          expect(mockRepository.savedChoice, isFalse);
          expect(viewModel.state.canRequestAds, isFalse);
          expect(
            viewModel.state.loadStatus,
            equals(AdConsentLoadStatus.ready),
          );
          expect(mockAdsGateway.initializeCalled, isFalse);
        },
      );

      test('notifica listeners', () async {
        final viewModel = buildViewModel();
        int notifyCount = 0;
        viewModel.addListener(() => notifyCount++);
        await viewModel.submitUserChoice(true);
        expect(notifyCount, greaterThanOrEqualTo(1));
      });
    });

    group('plataforma sem anúncios', () {
      test('initialize() fica pronto sem pedir consentimento', () async {
        final viewModel = buildViewModel(isPlatformSupported: false);
        final statuses = <AdConsentLoadStatus>[];
        viewModel.addListener(() => statuses.add(viewModel.state.loadStatus));

        await viewModel.initialize();

        expect(statuses, [AdConsentLoadStatus.ready]);
        expect(mockAdsGateway.initializeCalled, isFalse);
      });

      test('submitUserChoice() não faz nada', () async {
        final viewModel = buildViewModel(isPlatformSupported: false);

        await viewModel.submitUserChoice(true);

        expect(mockRepository.savedChoice, isNull);
        expect(viewModel.state.canRequestAds, isFalse);
        expect(mockAdsGateway.initializeCalled, isFalse);
      });
    });

    group('falha do SDK', () {
      setUp(() {
        mockAdsGateway.initializeResult = Result.failure(
          ErrorType.adInitError,
          'sem rede',
        );
      });

      test('termina em failed e mantém o consentimento', () async {
        final viewModel = buildViewModel();
        await viewModel.submitUserChoice(true);

        expect(viewModel.state.loadStatus, AdConsentLoadStatus.failed);
        expect(viewModel.state.canRequestAds, isTrue);
      });

      test('retryInitialization() recupera depois da falha', () async {
        final viewModel = buildViewModel();
        await viewModel.submitUserChoice(true);

        mockAdsGateway.initializeResult = Result.success(true);
        await viewModel.retryInitialization();

        expect(viewModel.state.loadStatus, AdConsentLoadStatus.ready);
        expect(mockAdsGateway.initializeCallCount, 2);
      });

      test('retryInitialization() não faz nada sem falha anterior', () async {
        mockAdsGateway.initializeResult = Result.success(true);
        final viewModel = buildViewModel();
        await viewModel.submitUserChoice(true);

        await viewModel.retryInitialization();

        expect(mockAdsGateway.initializeCallCount, 1);
      });
    });

    group('SDK lento', () {
      late Completer<Result<bool>> pending;

      setUp(() {
        pending = Completer<Result<bool>>();
        mockAdsGateway.pendingInitialization = pending;
      });

      test('a escolha vale na hora e o SDK fica em loading', () async {
        final viewModel = buildViewModel();
        unawaited(viewModel.submitUserChoice(true));

        expect(viewModel.state.canRequestAds, isTrue);
        expect(viewModel.state.loadStatus, AdConsentLoadStatus.loading);
      });

      test('aceitar duas vezes inicia o SDK uma única vez', () async {
        final viewModel = buildViewModel();
        final first = viewModel.submitUserChoice(true);
        await viewModel.submitUserChoice(true);
        await pumpEventQueue();
        pending.complete(Result.success(true));
        await first;

        expect(mockAdsGateway.initializeCallCount, 1);
        expect(viewModel.state.loadStatus, AdConsentLoadStatus.ready);
      });

      test('recusar enquanto o SDK inicia prevalece', () async {
        final viewModel = buildViewModel();
        final accepting = viewModel.submitUserChoice(true);
        await pumpEventQueue();
        await viewModel.submitUserChoice(false);
        pending.complete(
          Result.failure(ErrorType.adInitError, 'tempo esgotado'),
        );
        await accepting;

        expect(mockRepository.savedChoice, isFalse);
        expect(viewModel.state.canRequestAds, isFalse);
        expect(viewModel.state.loadStatus, AdConsentLoadStatus.ready);
      });
    });

    test('falha do SDK ou do armazenamento não derruba a escolha', () async {
      mockAdsGateway.shouldFailApplyingConsent = true;
      mockRepository.shouldFailSaving = true;
      final viewModel = buildViewModel();

      await viewModel.submitUserChoice(true);

      expect(viewModel.state.canRequestAds, isTrue);
      expect(viewModel.state.loadStatus, AdConsentLoadStatus.ready);
      expect(mockLogger.warningMessages, hasLength(2));
    });

    test('a escolha é repassada ao SDK', () async {
      final viewModel = buildViewModel();

      await viewModel.submitUserChoice(true);
      await viewModel.submitUserChoice(false);

      expect(mockAdsGateway.appliedConsents, [true, false]);
    });

    group('loadPersistedConsent()', () {
      test('define canRequestAds como true quando persistido é true', () async {
        mockRepository.savedChoice = true;
        final viewModel = buildViewModel();
        await viewModel.loadPersistedConsent();
        expect(viewModel.state.canRequestAds, isTrue);
      });

      test(
        'define canRequestAds como false quando persistido é false',
        () async {
          mockRepository.savedChoice = false;
          final viewModel = buildViewModel();
          await viewModel.loadPersistedConsent();
          expect(viewModel.state.canRequestAds, isFalse);
        },
      );

      test('mantém canRequestAds false quando chave ausente', () async {
        mockRepository = MockAdConsentRepository();
        final viewModel = buildViewModel();
        await viewModel.loadPersistedConsent();
        expect(viewModel.state.canRequestAds, isFalse);
      });

      test('notifica listeners', () async {
        final viewModel = buildViewModel();
        int notifyCount = 0;
        viewModel.addListener(() => notifyCount++);
        await viewModel.loadPersistedConsent();
        expect(notifyCount, 1);
      });

      test('não altera loadStatus', () async {
        final viewModel = buildViewModel();
        await viewModel.loadPersistedConsent();
        expect(
          viewModel.state.loadStatus,
          equals(AdConsentLoadStatus.initial),
        );
      });
    });

    group('AdConsentState.copyWith()', () {
      test('altera canRequestAds mantendo outros campos', () {
        const state = AdConsentState(
          canRequestAds: false,
          loadStatus: AdConsentLoadStatus.ready,
        );
        final updated = state.copyWith(canRequestAds: true);
        expect(updated.canRequestAds, isTrue);
        expect(updated.loadStatus, equals(AdConsentLoadStatus.ready));
        expect(updated.errorMessage, isNull);
      });

      test('altera loadStatus mantendo canRequestAds', () {
        const state = AdConsentState(canRequestAds: true);
        final updated = state.copyWith(
          loadStatus: AdConsentLoadStatus.failed,
        );
        expect(updated.loadStatus, equals(AdConsentLoadStatus.failed));
        expect(updated.canRequestAds, isTrue);
      });

      test('altera errorMessage', () {
        const state = AdConsentState();
        final updated = state.copyWith(errorMessage: 'erro de teste');
        expect(updated.errorMessage, equals('erro de teste'));
      });

      test('sem argumentos retorna estado equivalente', () {
        const state = AdConsentState(
          canRequestAds: true,
          loadStatus: AdConsentLoadStatus.loading,
          errorMessage: 'msg',
        );
        final updated = state.copyWith();
        expect(updated.canRequestAds, equals(state.canRequestAds));
        expect(updated.loadStatus, equals(state.loadStatus));
        expect(updated.errorMessage, equals(state.errorMessage));
      });
    });
  });
}
