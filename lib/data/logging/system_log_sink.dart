import 'package:calculator_05122025/data/logging/log_record.dart';
import 'package:calculator_05122025/data/logging/log_sink.dart';
import 'package:flutter/foundation.dart';

final class SystemLogSink implements LogSink {
  const SystemLogSink();

  @override
  void write(LogRecord record) {
    debugPrint(record.formattedMessage);
    if (record.error != null) debugPrint('${record.error}');
    if (record.stackTrace != null) debugPrint('${record.stackTrace}');
  }
}
