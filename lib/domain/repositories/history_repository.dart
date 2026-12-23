import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/domain/result.dart';

abstract interface class HistoryRepository {
  Future<Result<List<CalculationHistory>>> load();

  Future<Result<bool>> save(List<CalculationHistory> history);

  Future<Result<bool>> clear();
}
