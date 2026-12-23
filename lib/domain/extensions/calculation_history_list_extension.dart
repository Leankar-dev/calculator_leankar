import 'package:calculator_05122025/domain/constants/history_limits.dart';
import 'package:calculator_05122025/domain/entities/calculation_history.dart';

extension CalculationHistoryListExtension on List<CalculationHistory> {
  List<CalculationHistory> withEntryAtFront(CalculationHistory entry) =>
      [entry].withOlderEntries(this);

  List<CalculationHistory> withOlderEntries(
    List<CalculationHistory> olderEntries,
  ) {
    return [
      ...this,
      ...olderEntries,
    ].take(HistoryLimits.maxItems).toList();
  }
}
