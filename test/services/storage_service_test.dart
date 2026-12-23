import 'package:calculator_05122025/models/calculation_history.dart';
import 'package:calculator_05122025/services/storage_service.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:calculator_05122025/utils/enums/error_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../mocks/mock_logger_service.dart';

void main() {
  late StorageService storage;

  CalculationHistory entry(String expression) => CalculationHistory(
    expression: expression,
    result: '3',
    timestamp: DateTime.utc(2026, 12, 23),
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storage = StorageService(logger: MockLoggerService());
  });

  test('sem dados salvos carrega histórico vazio', () async {
    final result = await storage.loadHistory();

    expect(result.value, isEmpty);
  });

  test('o que foi salvo é carregado na mesma ordem', () async {
    final saved = await storage.saveHistory([entry('1 + 2'), entry('2 + 1')]);
    final loaded = await storage.loadHistory();

    expect(saved.isSuccess, isTrue);
    expect(
      loaded.value.map((item) => item.expression),
      ['1 + 2', '2 + 1'],
    );
  });

  test('dados corrompidos são apagados e devolvem falha', () async {
    SharedPreferences.setMockInitialValues({
      AppStrings.prefHistoryKey: '{quebrado',
    });

    final result = await storage.loadHistory();

    final prefs = await SharedPreferences.getInstance();
    expect(result.error, ErrorType.corruptedData);
    expect(prefs.containsKey(AppStrings.prefHistoryKey), isFalse);
  });

  test('valor de outro tipo devolve erro de carregamento', () async {
    SharedPreferences.setMockInitialValues({AppStrings.prefHistoryKey: 42});

    final result = await storage.loadHistory();

    expect(result.error, ErrorType.historyLoadError);
  });

  test('os históricos básico e científico são independentes', () async {
    await storage.saveHistory([entry('básica')]);
    await storage.saveHistory([
      entry('científica'),
    ], key: AppStrings.prefScientificHistoryKey);

    final cleared = await storage.clearHistory();
    final basic = await storage.loadHistory();
    final scientific = await storage.loadHistory(
      key: AppStrings.prefScientificHistoryKey,
    );

    expect(cleared.isSuccess, isTrue);
    expect(basic.value, isEmpty);
    expect(scientific.value.single.expression, 'científica');
  });
}
