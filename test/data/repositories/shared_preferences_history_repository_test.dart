import 'package:calculator_05122025/data/repositories/shared_preferences_history_repository.dart';
import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../mocks/mock_app_logger.dart';

void main() {
  late SharedPreferencesHistoryRepository repository;
  late SharedPreferencesHistoryRepository scientificRepository;

  CalculationHistory entry(String expression) => CalculationHistory(
    expression: expression,
    result: '3',
    timestamp: DateTime.utc(2026, 12, 23),
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repository = SharedPreferencesHistoryRepository(
      key: AppStrings.prefHistoryKey,
      logger: MockAppLogger(),
    );
    scientificRepository = SharedPreferencesHistoryRepository(
      key: AppStrings.prefScientificHistoryKey,
      logger: MockAppLogger(),
    );
  });

  test('sem dados salvos carrega histórico vazio', () async {
    final result = await repository.load();

    expect(result.value, isEmpty);
  });

  test('o que foi salvo é carregado na mesma ordem', () async {
    final saved = await repository.save([entry('1 + 2'), entry('2 + 1')]);
    final loaded = await repository.load();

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

    final result = await repository.load();

    final prefs = await SharedPreferences.getInstance();
    expect(result.error, ErrorType.corruptedData);
    expect(prefs.containsKey(AppStrings.prefHistoryKey), isFalse);
  });

  test('valor de outro tipo devolve erro de carregamento', () async {
    SharedPreferences.setMockInitialValues({AppStrings.prefHistoryKey: 42});

    final result = await repository.load();

    expect(result.error, ErrorType.historyLoadError);
  });

  test('os históricos básico e científico são independentes', () async {
    await repository.save([entry('básica')]);
    await scientificRepository.save([entry('científica')]);

    final cleared = await repository.clear();
    final basic = await repository.load();
    final scientific = await scientificRepository.load();

    expect(cleared.isSuccess, isTrue);
    expect(basic.value, isEmpty);
    expect(scientific.value.single.expression, 'científica');
  });
}
