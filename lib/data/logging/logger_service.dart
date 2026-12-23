import 'package:calculator_05122025/data/logging/developer_log_sink.dart';
import 'package:calculator_05122025/data/logging/log_level.dart';
import 'package:calculator_05122025/data/logging/log_record.dart';
import 'package:calculator_05122025/data/logging/log_sink.dart';
import 'package:calculator_05122025/data/logging/system_log_sink.dart';
import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:flutter/foundation.dart';

class LoggerService implements AppLogger {
  LoggerService({
    this._sinks = _defaultSinks,
    this._minLevel = _defaultMinLevel,
  });

  static const List<LogSink> _defaultSinks = kReleaseMode
      ? [SystemLogSink()]
      : [DeveloperLogSink()];
  static const LogLevel _defaultMinLevel = kDebugMode
      ? LogLevel.debug
      : LogLevel.warning;

  final List<LogSink> _sinks;
  final LogLevel _minLevel;

  @override
  void debug(String message, {String? tag, Object? data}) {
    _log(LogLevel.debug, message, tag: tag, data: data);
  }

  @override
  void info(String message, {String? tag, Object? data}) {
    _log(LogLevel.info, message, tag: tag, data: data);
  }

  @override
  void warning(String message, {String? tag, Object? data}) {
    _log(LogLevel.warning, message, tag: tag, data: data);
  }

  @override
  void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _log(
      LogLevel.error,
      message,
      tag: tag,
      data: error,
      stackTrace: stackTrace,
    );
  }

  @override
  void logError(
    ErrorType errorType, {
    String? tag,
    String? details,
    Object? error,
    StackTrace? stackTrace,
  }) {
    final message = details != null
        ? '${errorType.fullMessage} - $details'
        : errorType.fullMessage;

    _log(
      LogLevel.error,
      message,
      tag: tag ?? 'ErrorType.${errorType.name}',
      data: error,
      stackTrace: stackTrace,
    );
  }

  @override
  void logCalculation({
    required String operation,
    required String firstOperand,
    required String secondOperand,
    required String result,
  }) {
    debug(
      'Cálculo: $firstOperand $operation $secondOperand = $result',
      tag: 'Calculator',
    );
  }

  @override
  void logStorage(String action, {bool success = true, String? details}) {
    if (success) {
      debug(
        'Storage: $action${details != null ? ' - $details' : ''}',
        tag: 'Storage',
      );
    } else {
      warning(
        'Storage falhou: $action${details != null ? ' - $details' : ''}',
        tag: 'Storage',
      );
    }
  }

  void _log(
    LogLevel level,
    String message, {
    String? tag,
    Object? data,
    StackTrace? stackTrace,
  }) {
    if (level.priority < _minLevel.priority) return;

    final record = LogRecord(
      level: level,
      message: message,
      timestamp: DateTime.now().toUtc(),
      tag: tag,
      error: data,
      stackTrace: stackTrace,
    );
    for (final sink in _sinks) {
      _writeSafely(sink, record);
    }
  }

  void _writeSafely(LogSink sink, LogRecord record) {
    try {
      sink.write(record);
    } catch (_) {
      return;
    }
  }
}
