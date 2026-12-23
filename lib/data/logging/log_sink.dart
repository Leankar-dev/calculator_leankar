import 'package:calculator_05122025/data/logging/log_record.dart';

abstract interface class LogSink {
  void write(LogRecord record);
}
