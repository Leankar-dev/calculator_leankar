import 'package:calculator_05122025/app/app_composition.dart';
import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('cada calculadora grava na chave de histórico dela', () async {
    SharedPreferences.setMockInitialValues({});
    final dependencies = AppComposition.create();
    CalculationHistory entry(String expression) => CalculationHistory(
      expression: expression,
      result: '1',
      timestamp: DateTime.utc(2026),
    );

    await dependencies.calculatorHistory.save([entry('básica')]);
    await dependencies.scientificHistory.save([entry('científica')]);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('calculation_history'), contains('básica'));
    expect(
      prefs.getString('scientific_calculation_history'),
      contains('científica'),
    );
  });
}
