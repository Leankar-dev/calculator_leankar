import 'package:calculator_05122025/domain/entities/expression_draft.dart';
import 'package:calculator_05122025/domain/enums/scientific_function_type.dart';
import 'package:calculator_05122025/domain/services/expression_editor.dart';
import 'package:calculator_05122025/domain/services/numeric_input_policy.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const editor = ExpressionEditor(
    inputPolicy: NumericInputPolicy(maxDigits: 3),
  );
  const empty = ExpressionDraft();

  List<String> tokensOf(ExpressionDraft draft) =>
      draft.tokens.map((token) => token.value).toList();

  ExpressionDraft typed(String digits, [ExpressionDraft start = empty]) =>
      digits.split('').fold(start, editor.appendDigit);

  group('digitação', () {
    test('acumula dígitos sem alterar o rascunho original', () {
      expect(typed('12').currentInput, '12');
      expect(empty.isEmpty, isTrue);
    });

    test('acima do limite devolve o mesmo rascunho', () {
      final full = typed('123');

      expect(editor.appendDigit(full, '4'), same(full));
    });

    test('substitui um valor marcado para recomeçar', () {
      final result = editor.replaceInput(empty, '42');

      expect(editor.appendDigit(result, '7').currentInput, '7');
      expect(editor.appendDecimal(result).currentInput, '0,');
    });

    test('vírgula completa o zero e não se repete', () {
      final decimal = editor.appendDecimal(empty);

      expect(decimal.currentInput, '0,');
      expect(editor.appendDecimal(decimal), same(decimal));
    });
  });

  group('operadores e parênteses', () {
    test('operador confirma o número digitado', () {
      final draft = editor.applyBinaryOperator(typed('12'), '+');

      expect(tokensOf(draft), ['12', '+']);
      expect(draft.currentInput, isEmpty);
    });

    test('operador seguido de operador substitui o anterior', () {
      final sum = editor.applyBinaryOperator(typed('1'), '+');

      expect(tokensOf(editor.applyBinaryOperator(sum, '×')), ['1', '×']);
      expect(tokensOf(editor.applyBinaryOperator(sum, '-')), ['1', '+', '-']);
    });

    test('só o menos pode iniciar a expressão', () {
      expect(editor.applyBinaryOperator(empty, '+'), same(empty));
      expect(tokensOf(editor.applyBinaryOperator(empty, '-')), ['-']);
    });

    test('fechar sem parêntese aberto não muda nada', () {
      final open = typed('5', editor.openParen(empty));

      expect(editor.closeParen(empty), same(empty));
      expect(tokensOf(editor.closeParen(open)), ['(', '5', ')']);
    });
  });

  group('apagar', () {
    test('apaga a função junto com o parêntese dela', () {
      final call = editor.appendFunction(empty, ScientificFunctionType.sin);

      expect(tokensOf(call), hasLength(2));
      expect(editor.removeLast(call).isEmpty, isTrue);
    });

    test('apaga primeiro o número em digitação', () {
      final sum = editor.applyBinaryOperator(typed('1'), '+');

      final erased = editor.removeLast(typed('2', sum));

      expect(erased.currentInput, isEmpty);
      expect(tokensOf(erased), ['1', '+']);
      expect(tokensOf(editor.removeLast(erased)), ['1']);
    });

    test('expoente cortado ao meio descarta o número inteiro', () {
      final draft = editor.replaceInput(empty, '1e5');

      expect(editor.removeLast(draft).currentInput, isEmpty);
    });

    test('rascunho vazio continua o mesmo', () {
      expect(editor.removeLast(empty), same(empty));
    });
  });

  test('só soma e subtração pendentes expõem o total acumulado', () {
    final sum = editor.applyBinaryOperator(typed('200'), '+');
    final product = editor.applyBinaryOperator(typed('200'), '×');

    expect(
      sum.tokensBeforePendingAdditiveOperator?.map((token) => token.value),
      ['200'],
    );
    expect(product.tokensBeforePendingAdditiveOperator, isNull);
    expect(sum.isIncomplete, isTrue);
  });
}
