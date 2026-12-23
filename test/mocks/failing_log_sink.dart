import 'package:calculator_05122025/models/log_record.dart';
import 'package:calculator_05122025/services/log_sink.dart';

class FailingLogSink implements LogSink {
  @override
  void write(LogRecord record) => throw StateError('sink indisponível');
}
