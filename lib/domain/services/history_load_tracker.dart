import 'package:calculator_05122025/domain/entities/calculation_history.dart';

final class HistoryLoadTracker {
  Set<CalculationHistory>? _entriesBeforeLoad;

  bool get isActive => _entriesBeforeLoad != null;

  void start(List<CalculationHistory> currentHistory) {
    _entriesBeforeLoad = currentHistory.toSet();
  }

  void cancel() {
    _entriesBeforeLoad = null;
  }

  List<CalculationHistory> finish(List<CalculationHistory> currentHistory) {
    final entriesBeforeLoad = _entriesBeforeLoad ?? const {};
    _entriesBeforeLoad = null;
    return currentHistory
        .where((entry) => !entriesBeforeLoad.contains(entry))
        .toList();
  }
}
