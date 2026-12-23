import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_coverage.dart';

void main() {
  const parser = CoverageReportParser();

  String record(String path, {required int hit, required int found}) =>
      'SF:$path\nDA:1,1\nLF:$found\nLH:$hit\nend_of_record\n';

  test('soma as linhas cobertas de todos os arquivos', () {
    final summary = parser.parse(
      record('lib/a.dart', hit: 9, found: 10) +
          record('lib/b.dart', hit: 6, found: 10),
    );

    expect(summary.coveredLines, 15);
    expect(summary.totalLines, 20);
    expect(summary.percentage, 75);
  });

  test('ignora código gerado, com barra do Windows ou do Linux', () {
    final summary = parser.parse(
      record('lib/a.dart', hit: 1, found: 2) +
          record('lib/utils/env/app_env.g.dart', hit: 0, found: 50) +
          record('lib/l10n/app_localizations.dart', hit: 0, found: 50) +
          record(r'lib\l10n\app_localizations_pt.dart', hit: 0, found: 50),
    );

    expect(summary.totalLines, 2);
  });

  test('aceita quebras de linha do Windows', () {
    final summary = parser.parse(
      record('lib/a.dart', hit: 1, found: 2).replaceAll('\n', '\r\n'),
    );

    expect(summary.percentage, 50);
  });

  test('relatório sem linhas não atinge nenhum mínimo', () {
    final summary = parser.parse('');

    expect(summary.percentage, 0);
    expect(summary.meets(1), isFalse);
  });

  test('aceita o valor exato do mínimo e recusa abaixo dele', () {
    const summary = CoverageSummary(coveredLines: 85, totalLines: 100);

    expect(summary.meets(85), isTrue);
    expect(summary.meets(85.1), isFalse);
  });

  test('só aceita um mínimo entre 0 e 100', () {
    expect(parseMinimumCoverage(['85']), 85);
    expect(parseMinimumCoverage(['92.5']), 92.5);
    for (final arguments in [
      <String>[],
      ['abc'],
      ['-1'],
      ['101'],
      ['NaN'],
      ['85', '90'],
    ]) {
      expect(parseMinimumCoverage(arguments), isNull, reason: '$arguments');
    }
  });
}
