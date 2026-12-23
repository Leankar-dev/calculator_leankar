import 'package:calculator_05122025/domain/entities/expression_draft.dart';
import 'package:calculator_05122025/domain/entities/expression_token.dart';
import 'package:calculator_05122025/domain/enums/scientific_function_insertion.dart';
import 'package:calculator_05122025/domain/enums/scientific_function_type.dart';
import 'package:calculator_05122025/domain/enums/token_type.dart';
import 'package:calculator_05122025/domain/extensions/expression_token_extension.dart';
import 'package:calculator_05122025/domain/services/numeric_input_policy.dart';
import 'package:calculator_05122025/utils/constants/app_scientific_lexemes.dart';
import 'package:calculator_05122025/utils/constants/app_scientific_strings.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';

final class ExpressionEditor {
  const ExpressionEditor({this._inputPolicy = const NumericInputPolicy()});

  static const ExpressionToken _openParen = ExpressionToken(
    type: TokenType.openParen,
    value: AppScientificStrings.openParen,
  );
  static const ExpressionToken _closeParen = ExpressionToken(
    type: TokenType.closeParen,
    value: AppScientificStrings.closeParen,
  );
  static const ExpressionToken _unaryMinus = ExpressionToken(
    type: TokenType.unaryMinus,
    value: AppStrings.subtractionSymbol,
  );
  static const ExpressionToken _power = ExpressionToken(
    type: TokenType.binaryOperator,
    value: AppScientificLexemes.power,
  );

  static final RegExp _completeNumberPattern = RegExp(
    r'^-?\d+(,\d*)?([eE][+-]?\d+)?$',
  );

  final NumericInputPolicy _inputPolicy;

  ExpressionDraft appendDigit(ExpressionDraft draft, String digit) {
    final base = draft.shouldResetCurrentInput ? '' : draft.currentInput;
    if (!_inputPolicy.accepts(currentInput: base, character: digit)) {
      return draft;
    }
    return draft.copyWith(
      currentInput: base + digit,
      shouldResetCurrentInput: false,
    );
  }

  ExpressionDraft appendDecimal(ExpressionDraft draft) {
    final base = draft.shouldResetCurrentInput ? '' : draft.currentInput;
    if (base.contains(AppStrings.decimalSeparator)) return draft;

    final integerPart = base.isEmpty ? AppStrings.initialDisplayValue : base;
    return draft.copyWith(
      currentInput: '$integerPart${AppStrings.decimalSeparator}',
      shouldResetCurrentInput: false,
    );
  }

  ExpressionDraft replaceInput(ExpressionDraft draft, String number) =>
      draft.copyWith(currentInput: number, shouldResetCurrentInput: true);

  ExpressionDraft openParen(ExpressionDraft draft) =>
      _append(draft, const [_openParen]);

  ExpressionDraft closeParen(ExpressionDraft draft) =>
      draft.tokens.unclosedParenCount > 0
      ? _append(draft, const [_closeParen])
      : draft;

  ExpressionDraft appendNumber(ExpressionDraft draft, String number) =>
      _append(draft, [ExpressionToken(type: TokenType.number, value: number)]);

  ExpressionDraft appendConstant(ExpressionDraft draft, String constant) =>
      _append(draft, [
        ExpressionToken(type: TokenType.constant, value: constant),
      ]);

  ExpressionDraft appendFunction(
    ExpressionDraft draft,
    ScientificFunctionType function,
  ) {
    ExpressionToken lexemeAs(TokenType type) =>
        ExpressionToken(type: type, value: function.lexeme);

    return switch (function.insertion) {
      ScientificFunctionInsertion.prefixFunction => _append(draft, [
        lexemeAs(TokenType.unaryFunction),
        _openParen,
      ]),
      ScientificFunctionInsertion.postfixOperator => _append(draft, [
        lexemeAs(TokenType.postfixOperator),
      ]),
      ScientificFunctionInsertion.powerOfNumber => _append(draft, [
        lexemeAs(TokenType.number),
        _power,
      ]),
      ScientificFunctionInsertion.powerOfConstant => _append(draft, [
        lexemeAs(TokenType.constant),
        _power,
      ]),
      ScientificFunctionInsertion.notInsertable => draft,
    };
  }

  ExpressionDraft applyBinaryOperator(ExpressionDraft draft, String operator) {
    final operatorToken = ExpressionToken(
      type: TokenType.binaryOperator,
      value: operator,
    );
    if (!draft.expectsNewOperand) return _append(draft, [operatorToken]);
    if (operator == AppStrings.subtractionSymbol) {
      return _append(draft, const [_unaryMinus]);
    }

    final tokens = draft.tokens;
    if (tokens.isEmpty || tokens.last.type != TokenType.binaryOperator) {
      return draft;
    }
    return draft.copyWith(
      tokens: [...tokens.take(tokens.length - 1), operatorToken],
    );
  }

  ExpressionDraft removeLast(ExpressionDraft draft) {
    final input = draft.currentInput;
    if (input.isNotEmpty) {
      final trimmed = input.substring(0, input.length - 1);
      return draft.copyWith(
        currentInput: _completeNumberPattern.hasMatch(trimmed) ? trimmed : '',
        shouldResetCurrentInput: false,
      );
    }

    final tokens = draft.tokens;
    if (tokens.isEmpty) return draft;

    final removesFunctionCall =
        tokens.last.type == TokenType.openParen &&
        tokens.length > 1 &&
        tokens[tokens.length - 2].type == TokenType.unaryFunction;
    final removedCount = removesFunctionCall ? 2 : 1;
    return draft.copyWith(
      tokens: tokens.sublist(0, tokens.length - removedCount),
    );
  }

  ExpressionDraft commitInput(ExpressionDraft draft) {
    if (draft.currentInput.isEmpty) return draft;
    return draft.copyWith(
      tokens: [
        ...draft.tokens,
        ExpressionToken(type: TokenType.number, value: draft.currentInput),
      ],
      currentInput: '',
    );
  }

  ExpressionDraft _append(
    ExpressionDraft draft,
    List<ExpressionToken> newTokens,
  ) {
    final committed = commitInput(draft);
    return committed.copyWith(tokens: [...committed.tokens, ...newTokens]);
  }
}
