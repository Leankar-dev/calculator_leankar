import 'package:calculator_05122025/data/logging/log_record.dart';
import 'package:calculator_05122025/data/logging/log_sink.dart';

class FailingLogSink implements LogSink {
  @override
  void write(LogRecord record) => throw StateError('sink indisponível');
}
