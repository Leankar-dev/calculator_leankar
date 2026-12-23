import 'dart:io';

final class CoverageSummary {
  const CoverageSummary({required this.coveredLines, required this.totalLines});

  final int coveredLines;
  final int totalLines;

  double get percentage =>
      totalLines == 0 ? 0 : coveredLines * 100 / totalLines;

  bool meets(double minimumPercentage) => percentage >= minimumPercentage;
}

final class CoverageReportParser {
  const CoverageReportParser();

  static const String _sourceFilePrefix = 'SF:';
  static const String _linesFoundPrefix = 'LF:';
  static const String _linesHitPrefix = 'LH:';
  static final RegExp _generatedFile = RegExp(
    r'(?:\.g\.dart|[/\\]app_localizations\w*\.dart)$',
  );

  CoverageSummary parse(String report) {
    var isGenerated = false;
    var coveredLines = 0;
    var totalLines = 0;

    for (final line in report.split('\n').map((line) => line.trim())) {
      if (line.startsWith(_sourceFilePrefix)) {
        isGenerated = _generatedFile.hasMatch(line);
      } else if (!isGenerated && line.startsWith(_linesFoundPrefix)) {
        totalLines += int.parse(line.substring(_linesFoundPrefix.length));
      } else if (!isGenerated && line.startsWith(_linesHitPrefix)) {
        coveredLines += int.parse(line.substring(_linesHitPrefix.length));
      }
    }

    return CoverageSummary(coveredLines: coveredLines, totalLines: totalLines);
  }
}

double? parseMinimumCoverage(List<String> arguments) {
  if (arguments.length != 1) return null;
  final minimum = double.tryParse(arguments.single);
  if (minimum == null || !(minimum >= 0 && minimum <= 100)) return null;
  return minimum;
}

const String _reportPath = 'coverage/lcov.info';
const int _usageErrorExitCode = 64;
const int _missingReportExitCode = 66;

void main(List<String> arguments) {
  final minimum = parseMinimumCoverage(arguments);
  if (minimum == null) {
    stderr.writeln(
      'Uso: dart run tool/check_coverage.dart <mínimo de 0 a 100>',
    );
    exitCode = _usageErrorExitCode;
    return;
  }

  final report = File(_reportPath);
  if (!report.existsSync()) {
    stderr.writeln('$_reportPath não existe. Rode: flutter test --coverage');
    exitCode = _missingReportExitCode;
    return;
  }

  final summary = const CoverageReportParser().parse(report.readAsStringSync());
  final description =
      'Cobertura: ${summary.percentage.toStringAsFixed(2)}% '
      '(${summary.coveredLines}/${summary.totalLines} linhas), mínimo $minimum%.';
  if (summary.meets(minimum)) {
    stdout.writeln(description);
    return;
  }
  stderr.writeln(description);
  exitCode = 1;
}
