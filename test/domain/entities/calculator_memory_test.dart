import 'package:calculator_05122025/domain/entities/calculator_memory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('vazia não tem valor', () {
    const memory = CalculatorMemory.empty();

    expect(memory.hasValue, isFalse);
    expect(memory.value, 0);
  });

  test('somar e subtrair acumulam sem alterar a memória original', () {
    const empty = CalculatorMemory.empty();

    final accumulated = empty.add(7).subtract(2);

    expect(accumulated.value, 5);
    expect(accumulated.hasValue, isTrue);
    expect(empty.hasValue, isFalse);
  });

  test('acumulado igual a zero ainda conta como valor guardado', () {
    final memory = const CalculatorMemory.empty().add(3).subtract(3);

    expect(memory.value, 0);
    expect(memory.hasValue, isTrue);
  });
}
