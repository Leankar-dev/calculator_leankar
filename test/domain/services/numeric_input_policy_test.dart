import 'package:calculator_05122025/domain/services/numeric_input_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NumericInputPolicy', () {
    const policy = NumericInputPolicy();

    test('aceita até 15 dígitos e rejeita o 16º', () {
      expect(policy.accepts(currentInput: '1' * 14, character: '1'), isTrue);
      expect(policy.accepts(currentInput: '1' * 15, character: '1'), isFalse);
    });

    test('vírgula, sinal e separador de milhar não contam como dígito', () {
      expect(
        policy.accepts(currentInput: '-1.234.567.890.123,4', character: '5'),
        isTrue,
      );
      expect(
        policy.accepts(currentInput: '-1.234.567.890.123,45', character: '6'),
        isFalse,
      );
    });

    test('permite configurar o limite', () {
      const shortPolicy = NumericInputPolicy(maxDigits: 2);

      expect(shortPolicy.accepts(currentInput: '1', character: '2'), isTrue);
      expect(shortPolicy.accepts(currentInput: '12', character: '3'), isFalse);
    });
  });
}
