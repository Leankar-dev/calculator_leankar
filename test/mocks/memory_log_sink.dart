import 'package:calculator_05122025/models/log_record.dart';
import 'package:calculator_05122025/services/log_sink.dart';

class MemoryLogSink implements LogSink {
  final List<LogRecord> records = [];

  @override
  void write(LogRecord record) => records.add(record);
}
