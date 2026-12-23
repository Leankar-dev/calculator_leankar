import 'package:calculator_05122025/domain/entities/expression_token.dart';
import 'package:calculator_05122025/domain/enums/token_type.dart';
import 'package:calculator_05122025/domain/extensions/expression_token_extension.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';

final class ExpressionDraft {
  const ExpressionDraft({
    this.tokens = const [],
    this.currentInput = '',
    this.shouldResetCurrentInput = false,
  });

  final List<ExpressionToken> tokens;
  final String currentInput;
  final bool shouldResetCurrentInput;

  bool get isEmpty => tokens.isEmpty && currentInput.isEmpty;

  bool get expectsNewOperand => currentInput.isEmpty && tokens.expectsOperand;

  bool get isIncomplete =>
      currentInput.isEmpty &&
      tokens.isNotEmpty &&
      tokens.last.expectsOperandAfter;

  List<ExpressionToken>? get tokensBeforePendingAdditiveOperator {
    if (tokens.length < 2) return null;

    final pendingOperator = tokens.last;
    final isAdditive =
        pendingOperator.type == TokenType.binaryOperator &&
        (pendingOperator.value == AppStrings.additionSymbol ||
            pendingOperator.value == AppStrings.subtractionSymbol);
    return isAdditive ? tokens.sublist(0, tokens.length - 1) : null;
  }

  ExpressionDraft copyWith({
    List<ExpressionToken>? tokens,
    String? currentInput,
    bool? shouldResetCurrentInput,
  }) {
    return ExpressionDraft(
      tokens: tokens ?? this.tokens,
      currentInput: currentInput ?? this.currentInput,
      shouldResetCurrentInput:
          shouldResetCurrentInput ?? this.shouldResetCurrentInput,
    );
  }
}
