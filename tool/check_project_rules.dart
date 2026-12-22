import 'dart:io';

enum ProjectRule {
  comment('comentário proibido'),
  dotShorthand('dot shorthand proibido'),
  widgetFunction('função que retorna Widget (use uma classe)');

  const ProjectRule(this.description);

  final String description;
}

final class RuleViolation {
  const RuleViolation({
    required this.path,
    required this.line,
    required this.rule,
  });

  final String path;
  final int line;
  final ProjectRule rule;

  @override
  String toString() => '$path:$line  ${rule.description}';
}

final class ProjectRuleChecker {
  const ProjectRuleChecker();

  static const String _productionRoot = 'lib/';
  static const String _generatedLocalizationsPrefix =
      'lib/l10n/app_localizations';
  static const List<String> _generatedSuffixes = ['.g.dart', '.freezed.dart'];

  static final RegExp _stringLiteral = RegExp(
    r"'''[\s\S]*?'''"
    r'|"""[\s\S]*?"""'
    r"|'(?:\\.|[^'\\\n])*'"
    r'|"(?:\\.|[^"\\\n])*"',
  );
  static final RegExp _stringContent = RegExp(r'''[^\n'"]''');
  static final RegExp _nonLineBreak = RegExp(r'[^\n]');
  static final RegExp _comment = RegExp(r'//.*|/\*[\s\S]*?\*/');
  static final RegExp _dotShorthand = RegExp(
    r'(?:[(,:=\[{]|=>|\?\?|\?\s|\breturn\b|\bcase\b)\s*(\.[a-z_]\w*)',
  );
  static final RegExp _widgetFunction = RegExp(
    r'^[ \t]*(?:static[ \t]+)?(?:Widget\??|(?:List|Iterable)<Widget>)[ \t]+'
    r'(?:get[ \t]+\w+|(?!build\b|Function\b)\w+[ \t]*\()',
    multiLine: true,
  );

  bool isCheckable(String path) =>
      path.endsWith('.dart') &&
      !_generatedSuffixes.any(path.endsWith) &&
      !path.startsWith(_generatedLocalizationsPrefix);

  List<RuleViolation> check({required String path, required String source}) {
    final code = source.replaceAllMapped(
      _stringLiteral,
      (match) => _blank(match, _stringContent),
    );
    final codeWithoutComments = code.replaceAllMapped(
      _comment,
      (match) => _blank(match, _nonLineBreak),
    );

    RuleViolation violationAt(int offset, ProjectRule rule) => RuleViolation(
      path: path,
      line: '\n'.allMatches(code.substring(0, offset)).length + 1,
      rule: rule,
    );

    return [
      for (final match in _comment.allMatches(code))
        violationAt(match.start, ProjectRule.comment),
      for (final match in _dotShorthand.allMatches(codeWithoutComments))
        violationAt(
          match.end - match.group(1)!.length,
          ProjectRule.dotShorthand,
        ),
      if (path.startsWith(_productionRoot))
        for (final match in _widgetFunction.allMatches(codeWithoutComments))
          violationAt(match.start, ProjectRule.widgetFunction),
    ];
  }

  String _blank(Match match, RegExp characters) =>
      match[0]!.replaceAll(characters, ' ');
}

const List<String> _checkedRoots = ['lib', 'test', 'tool'];

void main() {
  const checker = ProjectRuleChecker();
  final violations = [
    for (final root in _checkedRoots)
      for (final entity in Directory(root).listSync(recursive: true))
        if (entity is File && checker.isCheckable(_portablePath(entity)))
          ...checker.check(
            path: _portablePath(entity),
            source: entity.readAsStringSync(),
          ),
  ];

  if (violations.isEmpty) {
    stdout.writeln('Nenhuma violação das regras do projeto.');
    return;
  }
  violations.forEach(stderr.writeln);
  stderr.writeln('${violations.length} violação(ões) encontrada(s).');
  exitCode = 1;
}

String _portablePath(File file) =>
    file.path.replaceAll(Platform.pathSeparator, '/');
