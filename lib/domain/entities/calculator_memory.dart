final class CalculatorMemory {
  const CalculatorMemory.empty() : value = 0, hasValue = false;

  const CalculatorMemory._stored(this.value) : hasValue = true;

  final double value;
  final bool hasValue;

  CalculatorMemory add(double amount) =>
      CalculatorMemory._stored(value + amount);

  CalculatorMemory subtract(double amount) =>
      CalculatorMemory._stored(value - amount);
}
