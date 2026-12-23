import 'dart:convert';

import 'package:calculator_05122025/data/history/calculation_history_codec.dart';
import 'package:calculator_05122025/models/calculation_history.dart';
import 'package:calculator_05122025/utils/enums/error_type.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../mocks/mock_logger_service.dart';

void main() {
  const validItem = {
    'expression': '1 + 2',
    'result': '3',
    'timestamp': '2026-12-23T10:00:00.000Z',
  };

  late MockLoggerService logger;
  late CalculationHistoryCodec codec;

  setUp(() {
    logger = MockLoggerService();
    codec = CalculationHistoryCodec(logger: logger);
  });

  group('decode', () {
    test('texto vazio e lista vazia resultam em histórico vazio', () {
      expect(codec.decode('').value, isEmpty);
      expect(codec.decode('[]').value, isEmpty);
      expect(logger.warningMessages, isEmpty);
    });

    test('JSON malformado e raiz que não é lista são dados corrompidos', () {
      for (final corrupted in ['{quebrado', '{}', '"texto"', 'null']) {
        final result = codec.decode(corrupted);
        expect(result.error, ErrorType.corruptedData, reason: corrupted);
      }
      expect(logger.loggedErrorTypes, hasLength(4));
    });

    final invalidItems = <String, Object?>{
      'item que não é mapa': 42,
      'item nulo': null,
      'campo ausente': {'expression': '1 + 2', 'result': '3'},
      'tipo errado': {...validItem, 'result': 3},
      'timestamp inválido': {...validItem, 'timestamp': 'ontem'},
    };
    for (final MapEntry(key: description, value: invalidItem)
        in invalidItems.entries) {
      test('$description é ignorado e avisado', () {
        final result = codec.decode(jsonEncode([invalidItem, validItem]));

        expect(result.value.single.expression, '1 + 2');
        expect(logger.warningMessages.single, contains('1 itens'));
      });
    }
  });

  test('encode seguido de decode preserva os dados em UTC', () {
    final original = CalculationHistory(
      expression: '√(9) × 2',
      result: '6',
      timestamp: DateTime.utc(2026, 12, 23, 10, 30),
    );

    final restored = codec.decode(codec.encode([original])).value.single;

    expect(restored.expression, original.expression);
    expect(restored.result, original.result);
    expect(restored.timestamp, original.timestamp);
    expect(restored.timestamp.isUtc, isTrue);
  });
}
