import 'package:calculator_05122025/data/logging/log_level.dart';

final class LogRecord {
  const LogRecord({
    required this.level,
    required this.message,
    required this.timestamp,
    this.tag,
    this.error,
    this.stackTrace,
  });

  final LogLevel level;
  final String message;
  final DateTime timestamp;
  final String? tag;
  final Object? error;
  final StackTrace? stackTrace;

  String get formattedMessage {
    final tagPrefix = tag != null ? '[$tag] ' : '';
    return '${level.label} ${timestamp.toIso8601String()} $tagPrefix$message';
  }
}
