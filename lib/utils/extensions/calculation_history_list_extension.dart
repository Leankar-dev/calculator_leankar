import 'package:calculator_05122025/models/calculation_history.dart';
import 'package:calculator_05122025/utils/constants/app_sizes.dart';

extension CalculationHistoryListExtension on List<CalculationHistory> {
  List<CalculationHistory> withEntryAtFront(CalculationHistory entry) =>
      [entry].withOlderEntries(this);

  List<CalculationHistory> withOlderEntries(
    List<CalculationHistory> olderEntries,
  ) {
    return [
      ...this,
      ...olderEntries,
    ].take(AppSizes.maxHistoryItems).toList();
  }
}
