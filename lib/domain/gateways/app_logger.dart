import 'package:calculator_05122025/domain/enums/error_type.dart';

abstract interface class AppLogger {
  void debug(String message, {String? tag, Object? data});

  void info(String message, {String? tag, Object? data});

  void warning(String message, {String? tag, Object? data});

  void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  });

  void logError(
    ErrorType errorType, {
    String? tag,
    String? details,
    Object? error,
    StackTrace? stackTrace,
  });

  void logCalculation({
    required String operation,
    required String firstOperand,
    required String secondOperand,
    required String result,
  });

  void logStorage(String action, {bool success = true, String? details});
}
