import 'dart:developer' as developer;

import 'package:calculator_05122025/data/logging/log_record.dart';
import 'package:calculator_05122025/data/logging/log_sink.dart';

final class DeveloperLogSink implements LogSink {
  const DeveloperLogSink();

  static const String _loggerName = 'Calculator';

  @override
  void write(LogRecord record) {
    developer.log(
      record.formattedMessage,
      name: _loggerName,
      level: record.level.developerLevel,
      error: record.error,
      stackTrace: record.stackTrace,
    );
  }
}
