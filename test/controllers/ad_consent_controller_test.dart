import 'dart:async';

import 'package:calculator_05122025/controllers/ad_consent_controller.dart';
import 'package:calculator_05122025/controllers/ad_consent_state.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:calculator_05122025/utils/enums/ad_consent_load_status.dart';
import 'package:calculator_05122025/utils/enums/error_type.dart';
import 'package:calculator_05122025/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unity_levelplay_mediation/unity_levelplay_mediation.dart';

import '../helpers/level_play_configuration_factory.dart';
import '../mocks/mock_level_play_ad_service.dart';
import '../mocks/mock_logger_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockLevelPlayAdService mockLevelPlayAdService;
  late MockLoggerService mockLogger;

  AdConsentController buildController({bool isPlatformSupported = true}) {
    return AdConsentController(
      levelPlayAdService: mockLevelPlayAdService,
      loggerService: mockLogger,
      isPlatformSupported: isPlatformSupported,
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockLevelPlayAdService = MockLevelPlayAdService()
      ..initializeResult = buildLevelPlaySuccess();
    mockLogger = MockLoggerService();
  });

  group('AdConsentController', () {
    group('Estado inicial', () {
      test('loadStatus deve ser initial', () {
        final controller = buildController();
        expect(
          controller.state.loadStatus,
          equals(AdConsentLoadStatus.initial),
        );
      });

      test('canRequestAds deve ser false', () {
        final controller = buildController();
        expect(controller.state.canRequestAds, isFalse);
      });

      test('errorMessage deve ser null', () {
        final controller = buildController();
        expect(controller.state.errorMessage, isNull);
      });
    });

    group('initialize() sem preferência salva', () {
      test('define loadStatus como pendingUserChoice', () async {
        final controller = buildController();
        await controller.initialize();
        expect(
          controller.state.loadStatus,
          equals(AdConsentLoadStatus.pendingUserChoice),
        );
      });

      test('mantém canRequestAds false', () async {
        final controller = buildController();
        await controller.initialize();
        expect(controller.state.canRequestAds, isFalse);
      });

      test('não chama levelPlayAdService.initialize()', () async {
        final controller = buildController();
        await controller.initialize();
        expect(mockLevelPlayAdService.initializeCalled, isFalse);
      });

      test('passa por loadStatus.loading antes de pendingUserChoice', () async {
        final controller = buildController();
        final statuses = <AdConsentLoadStatus>[];
        controller.addListener(() => statuses.add(controller.state.loadStatus));
        await controller.initialize();
        expect(statuses, contains(AdConsentLoadStatus.loading));
        expect(statuses, contains(AdConsentLoadStatus.pendingUserChoice));
      });
    });

    group('initialize() com preferência salva aceita', () {
      setUp(() {
        SharedPreferences.setMockInitialValues({
          AppStrings.prefAdConsentKey: true,
        });
      });

      test('define loadStatus como ready', () async {
        final controller = buildController();
        await controller.initialize();
        expect(
          controller.state.loadStatus,
          equals(AdConsentLoadStatus.ready),
        );
      });

      test('define canRequestAds como true', () async {
        final controller = buildController();
        await controller.initialize();
        expect(controller.state.canRequestAds, isTrue);
      });

      test('chama levelPlayAdService.initialize()', () async {
        final controller = buildController();
        await controller.initialize();
        expect(mockLevelPlayAdService.initializeCalled, isTrue);
      });
    });

    group('initialize() com preferência salva recusada', () {
      setUp(() {
        SharedPreferences.setMockInitialValues({
          AppStrings.prefAdConsentKey: false,
        });
      });

      test('define loadStatus como ready', () async {
        final controller = buildController();
        await controller.initialize();
        expect(
          controller.state.loadStatus,
          equals(AdConsentLoadStatus.ready),
        );
      });

      test('mantém canRequestAds false', () async {
        final controller = buildController();
        await controller.initialize();
        expect(controller.state.canRequestAds, isFalse);
      });

      test('não chama levelPlayAdService.initialize()', () async {
        final controller = buildController();
        await controller.initialize();
        expect(mockLevelPlayAdService.initializeCalled, isFalse);
      });
    });

    group('submitUserChoice()', () {
      test('aceitar grava preferência true e inicializa o serviço', () async {
        final controller = buildController();
        await controller.submitUserChoice(true);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool(AppStrings.prefAdConsentKey), isTrue);
        expect(controller.state.canRequestAds, isTrue);
        expect(
          controller.state.loadStatus,
          equals(AdConsentLoadStatus.ready),
        );
        expect(mockLevelPlayAdService.initializeCalled, isTrue);
      });

      test(
        'recusar grava preferência false e não inicializa o serviço',
        () async {
          final controller = buildController();
          await controller.submitUserChoice(false);

          final prefs = await SharedPreferences.getInstance();
          expect(prefs.getBool(AppStrings.prefAdConsentKey), isFalse);
          expect(controller.state.canRequestAds, isFalse);
          expect(
            controller.state.loadStatus,
            equals(AdConsentLoadStatus.ready),
          );
          expect(mockLevelPlayAdService.initializeCalled, isFalse);
        },
      );

      test('notifica listeners', () async {
        final controller = buildController();
        int notifyCount = 0;
        controller.addListener(() => notifyCount++);
        await controller.submitUserChoice(true);
        expect(notifyCount, greaterThanOrEqualTo(1));
      });
    });

    group('plataforma sem anúncios', () {
      test('initialize() fica pronto sem pedir consentimento', () async {
        final controller = buildController(isPlatformSupported: false);
        final statuses = <AdConsentLoadStatus>[];
        controller.addListener(() => statuses.add(controller.state.loadStatus));

        await controller.initialize();

        expect(statuses, [AdConsentLoadStatus.ready]);
        expect(mockLevelPlayAdService.initializeCalled, isFalse);
      });

      test('submitUserChoice() não faz nada', () async {
        final controller = buildController(isPlatformSupported: false);

        await controller.submitUserChoice(true);

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.containsKey(AppStrings.prefAdConsentKey), isFalse);
        expect(controller.state.canRequestAds, isFalse);
        expect(mockLevelPlayAdService.initializeCalled, isFalse);
      });
    });

    group('falha do SDK', () {
      setUp(() {
        mockLevelPlayAdService.initializeResult = Result.failure(
          ErrorType.adInitError,
          'sem rede',
        );
      });

      test('termina em failed e mantém o consentimento', () async {
        final controller = buildController();
        await controller.submitUserChoice(true);

        expect(controller.state.loadStatus, AdConsentLoadStatus.failed);
        expect(controller.state.canRequestAds, isTrue);
      });

      test('retryInitialization() recupera depois da falha', () async {
        final controller = buildController();
        await controller.submitUserChoice(true);

        mockLevelPlayAdService.initializeResult = buildLevelPlaySuccess();
        await controller.retryInitialization();

        expect(controller.state.loadStatus, AdConsentLoadStatus.ready);
        expect(mockLevelPlayAdService.initializeCallCount, 2);
      });

      test('retryInitialization() não faz nada sem falha anterior', () async {
        mockLevelPlayAdService.initializeResult = buildLevelPlaySuccess();
        final controller = buildController();
        await controller.submitUserChoice(true);

        await controller.retryInitialization();

        expect(mockLevelPlayAdService.initializeCallCount, 1);
      });
    });

    group('SDK lento', () {
      late Completer<Result<LevelPlayConfiguration>> pending;

      setUp(() {
        pending = Completer<Result<LevelPlayConfiguration>>();
        mockLevelPlayAdService.pendingInitialization = pending;
      });

      test('a escolha vale na hora e o SDK fica em loading', () async {
        final controller = buildController();
        unawaited(controller.submitUserChoice(true));

        expect(controller.state.canRequestAds, isTrue);
        expect(controller.state.loadStatus, AdConsentLoadStatus.loading);
      });

      test('aceitar duas vezes inicia o SDK uma única vez', () async {
        final controller = buildController();
        final first = controller.submitUserChoice(true);
        await controller.submitUserChoice(true);
        await pumpEventQueue();
        pending.complete(buildLevelPlaySuccess());
        await first;

        expect(mockLevelPlayAdService.initializeCallCount, 1);
        expect(controller.state.loadStatus, AdConsentLoadStatus.ready);
      });

      test('recusar enquanto o SDK inicia prevalece', () async {
        final controller = buildController();
        final accepting = controller.submitUserChoice(true);
        await pumpEventQueue();
        await controller.submitUserChoice(false);
        pending.complete(
          Result.failure(ErrorType.adInitError, 'tempo esgotado'),
        );
        await accepting;

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getBool(AppStrings.prefAdConsentKey), isFalse);
        expect(controller.state.canRequestAds, isFalse);
        expect(controller.state.loadStatus, AdConsentLoadStatus.ready);
      });
    });

    group('loadPersistedConsent()', () {
      test('define canRequestAds como true quando persistido é true', () async {
        SharedPreferences.setMockInitialValues({
          AppStrings.prefAdConsentKey: true,
        });
        final controller = buildController();
        await controller.loadPersistedConsent();
        expect(controller.state.canRequestAds, isTrue);
      });

      test(
        'define canRequestAds como false quando persistido é false',
        () async {
          SharedPreferences.setMockInitialValues({
            AppStrings.prefAdConsentKey: false,
          });
          final controller = buildController();
          await controller.loadPersistedConsent();
          expect(controller.state.canRequestAds, isFalse);
        },
      );

      test('mantém canRequestAds false quando chave ausente', () async {
        SharedPreferences.setMockInitialValues({});
        final controller = buildController();
        await controller.loadPersistedConsent();
        expect(controller.state.canRequestAds, isFalse);
      });

      test('notifica listeners', () async {
        final controller = buildController();
        int notifyCount = 0;
        controller.addListener(() => notifyCount++);
        await controller.loadPersistedConsent();
        expect(notifyCount, 1);
      });

      test('não altera loadStatus', () async {
        final controller = buildController();
        await controller.loadPersistedConsent();
        expect(
          controller.state.loadStatus,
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
