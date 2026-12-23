import 'package:calculator_05122025/data/logging/log_level.dart';
import 'package:calculator_05122025/data/logging/log_record.dart';
import 'package:calculator_05122025/data/logging/system_log_sink.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DebugPrintCallback originalDebugPrint;
  late List<String?> printedLines;

  setUp(() {
    originalDebugPrint = debugPrint;
    printedLines = [];
    debugPrint = (message, {wrapWidth}) => printedLines.add(message);
  });

  tearDown(() => debugPrint = originalDebugPrint);

  test('escreve nível, horário, tag e mensagem', () {
    const SystemLogSink().write(
      LogRecord(
        level: LogLevel.warning,
        message: 'aviso',
        timestamp: DateTime.utc(2026, 12, 23),
        tag: 'Teste',
      ),
    );

    expect(printedLines, ['WARN 2026-12-23T00:00:00.000Z [Teste] aviso']);
  });

  test('escreve o erro e a pilha quando existem', () {
    const SystemLogSink().write(
      LogRecord(
        level: LogLevel.error,
        message: 'falha',
        timestamp: DateTime.utc(2026, 12, 23),
        error: 'causa',
        stackTrace: StackTrace.fromString('pilha'),
      ),
    );

    expect(printedLines, [
      'ERROR 2026-12-23T00:00:00.000Z falha',
      'causa',
      'pilha',
    ]);
  });
}
