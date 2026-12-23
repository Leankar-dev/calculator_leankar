import 'package:flutter_test/flutter_test.dart';

import '../../tool/check_project_rules.dart';

void main() {
  const checker = ProjectRuleChecker();
  const libPath = 'lib/widgets/sample_widget.dart';
  const testPath = 'test/widgets/sample_widget_test.dart';

  List<ProjectRule> rulesFor(String source, {String path = libPath}) => [
    for (final violation in checker.check(path: path, source: source))
      violation.rule,
  ];

  group('comentários', () {
    test('acusa comentário de linha, de bloco e dartdoc', () {
      expect(rulesFor('final a = 1; // nota'), [ProjectRule.comment]);
      expect(rulesFor('/* nota\n   longa */\nfinal a = 1;'), [
        ProjectRule.comment,
      ]);
      expect(rulesFor('/// Documenta.\nclass A {}'), [ProjectRule.comment]);
    });

    test('ignora barras dentro de textos', () {
      expect(rulesFor("const url = 'https://leankar.dev';"), isEmpty);
      expect(rulesFor(r"const text = 'd\'água // pura';"), isEmpty);
      expect(rulesFor("const text = '''\n// linha\n''';"), isEmpty);
    });

    test('não procura outras violações dentro do comentário', () {
      expect(rulesFor('// use (.center)'), [ProjectRule.comment]);
    });
  });

  group('dot shorthand', () {
    test('acusa o atalho em argumento, atribuição, retorno e ternário', () {
      const sources = [
        'final w = Text(a, textAlign: .center);',
        'const Alignment a = .center;',
        'Alignment f() { return .center; }',
        'Alignment f() => .center;',
        'final a = f(ok ? .left : other);',
        'final a = switch (x) { case .left => 1, _ => 2 };',
      ];

      for (final source in sources) {
        expect(rulesFor(source), [ProjectRule.dotShorthand], reason: source);
      }
    });

    test('acusa o atalho no começo da linha e informa a linha dele', () {
      final violations = checker.check(
        path: libPath,
        source: 'final a = calculate(\n  .addition,\n);',
      );

      expect(violations.single.rule, ProjectRule.dotShorthand);
      expect(violations.single.line, 2);
    });

    test('ignora encadeamento, cascata, spread e acesso nulo', () {
      const sources = [
        'final a = items\n    .map(convert)\n    .toList();',
        'final a = Paint()\n  ..color = red;',
        'final a = [...items, ...?others];',
        'final a = item?.name;',
        'final a = OperationsType.addition;',
        'final a = .5;',
        "final a = f(' '.trim());",
      ];

      for (final source in sources) {
        expect(rulesFor(source), isEmpty, reason: source);
      }
    });
  });

  group('função que retorna Widget', () {
    test('acusa método, getter e lista em lib', () {
      const sources = [
        '  Widget _buildHeader() {}',
        '  static Widget header(String title) {}',
        '  Widget? _footer() => null;',
        '  Widget get header => const Text(title);',
        '  List<Widget> _buildRows() => [];',
      ];

      for (final source in sources) {
        expect(rulesFor(source), [ProjectRule.widgetFunction], reason: source);
      }
    });

    test('ignora build, campos e tipos de função', () {
      const sources = [
        '  Widget build(BuildContext context) {}',
        '  final Widget child;',
        '  Widget Function(BuildContext) builder;',
      ];

      for (final source in sources) {
        expect(rulesFor(source), isEmpty, reason: source);
      }
    });

    test('aceita métodos auxiliares em test', () {
      expect(
        rulesFor('  Widget buildTestWidget() {}', path: testPath),
        isEmpty,
      );
    });
  });

  test('ignora arquivos gerados e arquivos que não são Dart', () {
    expect(checker.isCheckable(libPath), isTrue);
    expect(checker.isCheckable('lib/utils/env/app_env.g.dart'), isFalse);
    expect(checker.isCheckable('lib/models/item.freezed.dart'), isFalse);
    expect(checker.isCheckable('lib/l10n/app_localizations_pt.dart'), isFalse);
    expect(checker.isCheckable('lib/l10n/app_pt.arb'), isFalse);
  });

  test('descreve a violação com caminho, linha e regra', () {
    final violation = checker
        .check(path: libPath, source: 'final a = 1;\n// nota')
        .single;

    expect('$violation', '$libPath:2  comentário proibido');
  });
}
