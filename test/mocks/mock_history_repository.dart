import 'dart:async';

import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/repositories/history_repository.dart';
import 'package:calculator_05122025/domain/result.dart';

class MockHistoryRepository implements HistoryRepository {
  List<CalculationHistory> _history = const [];
  bool shouldFail = false;
  Completer<void>? loadGate;

  @override
  Future<Result<List<CalculationHistory>>> load() async {
    await loadGate?.future;
    if (shouldFail) {
      return Result.failure(ErrorType.historyLoadError, 'Mock load error');
    }
    return Result.success(List.of(_history));
  }

  @override
  Future<Result<bool>> save(List<CalculationHistory> history) async {
    if (shouldFail) {
      return Result.failure(ErrorType.historySaveError, 'Mock save error');
    }
    _history = List.of(history);
    return Result.success(true);
  }

  @override
  Future<Result<bool>> clear() async {
    if (shouldFail) {
      return Result.failure(ErrorType.historyClearError, 'Mock clear error');
    }
    _history = const [];
    return Result.success(true);
  }
}
