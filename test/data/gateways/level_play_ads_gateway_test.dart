import 'package:calculator_05122025/data/gateways/level_play_ads_gateway.dart';
import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../mocks/mock_app_logger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LevelPlayAdsGateway', () {
    group('initialize()', () {
      test(
        'retorna Result.failure com ErrorType.adInitError quando o canal de plataforma do SDK não está disponível no ambiente de teste',
        () async {
          final result = await LevelPlayAdsGateway(logger: MockAppLogger())
              .initialize();

          expect(result.isFailure, isTrue);
          expect(result.error, equals(ErrorType.adInitError));
        },
      );

      test(
        'chamadas simultâneas compartilham a mesma inicialização em andamento',
        () async {
          final gateway = LevelPlayAdsGateway(logger: MockAppLogger());

          final first = gateway.initialize();
          final second = gateway.initialize();

          expect(identical(first, second), isTrue);
          await first;
        },
      );

      test(
        'após uma falha, uma nova chamada tenta inicializar novamente',
        () async {
          final gateway = LevelPlayAdsGateway(logger: MockAppLogger());

          final first = gateway.initialize();
          await first;
          final second = gateway.initialize();
          await second;

          expect(identical(first, second), isFalse);
        },
      );
    });
  });
}
