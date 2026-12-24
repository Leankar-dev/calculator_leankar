import 'package:calculator_05122025/domain/enums/imc_classification.dart';
import 'package:calculator_05122025/presentation/imc/imc_classification_range_extension.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const expectedRanges = {
    ImcClassification.underweight: '< 18,5',
    ImcClassification.normal: '18,5 – 24,9',
    ImcClassification.overweight: '25,0 – 29,9',
    ImcClassification.obesityI: '30,0 – 34,9',
    ImcClassification.obesityII: '35,0 – 39,9',
    ImcClassification.obesityIII: '≥ 40,0',
  };

  for (final MapEntry(key: classification, value: range)
      in expectedRanges.entries) {
    test('faixa de ${classification.name}', () {
      expect(classification.formattedRange, range);
    });
  }
}
