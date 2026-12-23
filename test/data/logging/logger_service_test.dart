import 'package:calculator_05122025/data/logging/log_level.dart';
import 'package:calculator_05122025/data/logging/logger_service.dart';
import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../mocks/failing_log_sink.dart';
import '../../mocks/memory_log_sink.dart';

void main() {
  late MemoryLogSink sink;

  setUp(() => sink = MemoryLogSink());

  group('nível mínimo de release', () {
    late LoggerService logger;

    setUp(() {
      logger = LoggerService(sinks: [sink], minLevel: LogLevel.warning);
    });

    test('warning e error chegam ao destino', () {
      logger.warning('aviso');
      logger.error('falha');

      expect(
        sink.records.map((record) => record.level),
        [LogLevel.warning, LogLevel.error],
      );
    });

    test('debug, info e cálculos são descartados', () {
      logger.debug('detalhe');
      logger.info('informação');
      logger.logCalculation(
        operation: '+',
        firstOperand: '1',
        secondOperand: '2',
        result: '3',
      );

      expect(sink.records, isEmpty);
    });

    test('logStorage registra apenas a falha', () {
      logger.logStorage('Histórico salvo', details: '2 itens');
      logger.logStorage('Salvar histórico', success: false);

      expect(sink.records.single.level, LogLevel.warning);
      expect(sink.records.single.message, contains('Salvar histórico'));
    });
  });

  group('conteúdo do registro', () {
    test('error leva tag, erro, pilha e horário em UTC', () {
      final logger = LoggerService(sinks: [sink], minLevel: LogLevel.debug);
      final error = StateError('quebrou');
      final stackTrace = StackTrace.current;

      logger.error(
        'falha',
        tag: 'Teste',
        error: error,
        stackTrace: stackTrace,
      );

      final record = sink.records.single;
      expect(record.tag, 'Teste');
      expect(record.error, error);
      expect(record.stackTrace, stackTrace);
      expect(record.timestamp.isUtc, isTrue);
    });

    test('logError usa a mensagem do tipo de erro e os detalhes', () {
      final logger = LoggerService(sinks: [sink], minLevel: LogLevel.debug);

      logger.logError(ErrorType.corruptedData, details: 'JSON');

      final record = sink.records.single;
      expect(
        record.message,
        '${ErrorType.corruptedData.fullMessage} - JSON',
      );
      expect(record.tag, 'ErrorType.corruptedData');
    });
  });

  test('um destino que falha não impede os outros', () {
    final logger = LoggerService(
      sinks: [FailingLogSink(), sink],
      minLevel: LogLevel.debug,
    );

    expect(() => logger.warning('aviso'), returnsNormally);
    expect(sink.records, hasLength(1));
  });
}
