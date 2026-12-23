import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';

class MockAppLogger implements AppLogger {
  final List<String> warningMessages = [];
  final List<ErrorType> loggedErrorTypes = [];

  @override
  void debug(String message, {String? tag, Object? data}) {}

  @override
  void info(String message, {String? tag, Object? data}) {}

  @override
  void warning(String message, {String? tag, Object? data}) {
    warningMessages.add(message);
  }

  @override
  void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {}

  @override
  void logError(
    ErrorType errorType, {
    String? tag,
    String? details,
    Object? error,
    StackTrace? stackTrace,
  }) {
    loggedErrorTypes.add(errorType);
  }

  @override
  void logCalculation({
    required String operation,
    required String firstOperand,
    required String secondOperand,
    required String result,
  }) {}

  @override
  void logStorage(String action, {bool success = true, String? details}) {}
}
