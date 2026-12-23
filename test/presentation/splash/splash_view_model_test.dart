import 'package:calculator_05122025/presentation/splash/splash_state.dart';
import 'package:calculator_05122025/presentation/splash/splash_status.dart';
import 'package:calculator_05122025/presentation/splash/splash_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../mocks/mock_app_logger.dart';

void main() {
  late MockAppLogger logger;
  late SplashViewModel viewModel;
  late int notifications;

  setUp(() {
    logger = MockAppLogger();
    viewModel = SplashViewModel(logger: logger);
    notifications = 0;
    viewModel.addListener(() => notifications++);
  });

  tearDown(() {
    viewModel.dispose();
  });

  group('estado inicial', () {
    test('começa ociosa, sem movimento reduzido e sem pulo solicitado', () {
      final state = viewModel.state;

      expect(state.status, SplashStatus.idle);
      expect(state.reduceMotion, isFalse);
      expect(state.skipRequested, isFalse);
      expect(state.isFinished, isFalse);
      expect(state.canSkip, isFalse);
    });
  });

  group('start', () {
    test('passa para running e guarda reduceMotion falso', () {
      viewModel.start(reduceMotion: false);

      expect(viewModel.state.status, SplashStatus.running);
      expect(viewModel.state.reduceMotion, isFalse);
      expect(viewModel.state.canSkip, isTrue);
    });

    test('passa para running e guarda reduceMotion verdadeiro', () {
      viewModel.start(reduceMotion: true);

      expect(viewModel.state.status, SplashStatus.running);
      expect(viewModel.state.reduceMotion, isTrue);
    });

    test('chamada repetida é ignorada e registrada', () {
      viewModel.start(reduceMotion: true);
      viewModel.start(reduceMotion: false);

      expect(viewModel.state.reduceMotion, isTrue);
      expect(logger.warningMessages, hasLength(1));
      expect(logger.warningMessages.single, contains('start'));
      expect(notifications, 1);
    });
  });

  group('requestSkip', () {
    test('marca o pulo solicitado quando está em running', () {
      viewModel.start(reduceMotion: false);

      viewModel.requestSkip();

      expect(viewModel.state.status, SplashStatus.running);
      expect(viewModel.state.skipRequested, isTrue);
      expect(viewModel.state.canSkip, isFalse);
    });

    test('segunda chamada é ignorada e registrada', () {
      viewModel.start(reduceMotion: false);
      viewModel.requestSkip();
      notifications = 0;

      viewModel.requestSkip();

      expect(notifications, 0);
      expect(logger.warningMessages, hasLength(1));
      expect(logger.warningMessages.single, contains('requestSkip'));
    });

    test('é ignorada em idle', () {
      viewModel.requestSkip();

      expect(viewModel.state.skipRequested, isFalse);
      expect(logger.warningMessages, hasLength(1));
    });

    test('é ignorada em exiting', () {
      viewModel.start(reduceMotion: false);
      viewModel.beginExit();

      viewModel.requestSkip();

      expect(viewModel.state.skipRequested, isFalse);
      expect(logger.warningMessages, hasLength(1));
    });

    test('é ignorada em finished', () {
      viewModel.start(reduceMotion: false);
      viewModel.finish();

      viewModel.requestSkip();

      expect(viewModel.state.skipRequested, isFalse);
      expect(logger.warningMessages, hasLength(1));
    });
  });

  group('beginExit', () {
    test('passa de running para exiting', () {
      viewModel.start(reduceMotion: false);

      viewModel.beginExit();

      expect(viewModel.state.status, SplashStatus.exiting);
    });

    test('é ignorada em idle', () {
      viewModel.beginExit();

      expect(viewModel.state.status, SplashStatus.idle);
      expect(logger.warningMessages, hasLength(1));
      expect(logger.warningMessages.single, contains('beginExit'));
    });

    test('é ignorada em exiting e em finished', () {
      viewModel.start(reduceMotion: false);
      viewModel.beginExit();
      viewModel.beginExit();
      expect(viewModel.state.status, SplashStatus.exiting);

      viewModel.finish();
      viewModel.beginExit();

      expect(viewModel.state.status, SplashStatus.finished);
      expect(logger.warningMessages, hasLength(2));
    });
  });

  group('finish', () {
    test('conclui a partir de running', () {
      viewModel.start(reduceMotion: false);

      viewModel.finish();

      expect(viewModel.state.status, SplashStatus.finished);
      expect(viewModel.state.isFinished, isTrue);
    });

    test('conclui a partir de exiting', () {
      viewModel.start(reduceMotion: false);
      viewModel.beginExit();

      viewModel.finish();

      expect(viewModel.state.status, SplashStatus.finished);
    });

    test('é ignorada em idle', () {
      viewModel.finish();

      expect(viewModel.state.status, SplashStatus.idle);
      expect(logger.warningMessages, hasLength(1));
      expect(logger.warningMessages.single, contains('finish'));
    });

    test('é ignorada em finished', () {
      viewModel.start(reduceMotion: false);
      viewModel.finish();
      notifications = 0;

      viewModel.finish();

      expect(viewModel.state.status, SplashStatus.finished);
      expect(notifications, 0);
      expect(logger.warningMessages, hasLength(1));
    });
  });

  group('notificações', () {
    test('cada transição válida notifica exatamente uma vez', () {
      viewModel.start(reduceMotion: false);
      expect(notifications, 1);

      viewModel.requestSkip();
      expect(notifications, 2);

      viewModel.beginExit();
      expect(notifications, 3);

      viewModel.finish();
      expect(notifications, 4);
    });

    test('transições inválidas não notificam', () {
      viewModel.beginExit();
      viewModel.finish();
      viewModel.requestSkip();

      expect(notifications, 0);
      expect(logger.warningMessages, hasLength(3));
    });
  });

  group('SplashState.copyWith', () {
    test('preserva os campos não informados', () {
      const original = SplashState(
        status: SplashStatus.running,
        reduceMotion: true,
        skipRequested: true,
      );

      final copy = original.copyWith();

      expect(copy.status, SplashStatus.running);
      expect(copy.reduceMotion, isTrue);
      expect(copy.skipRequested, isTrue);
    });

    test('substitui apenas os campos informados', () {
      const original = SplashState(reduceMotion: true);

      final copy = original.copyWith(status: SplashStatus.exiting);

      expect(copy.status, SplashStatus.exiting);
      expect(copy.reduceMotion, isTrue);
      expect(copy.skipRequested, isFalse);
    });
  });
}
