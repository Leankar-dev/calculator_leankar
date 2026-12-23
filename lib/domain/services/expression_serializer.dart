import 'package:calculator_05122025/domain/entities/expression_token.dart';
import 'package:calculator_05122025/domain/enums/token_type.dart';
import 'package:calculator_05122025/domain/extensions/expression_token_extension.dart';
import 'package:calculator_05122025/utils/constants/app_scientific_strings.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';

class ExpressionSerializer {
  ExpressionSerializer._();

  static const String _implicitMultiplication =
      ' ${AppStrings.multiplicationSymbol} ';

  static String serialize(List<ExpressionToken> tokens, String currentInput) {
    final buffer = StringBuffer();
    ExpressionToken? previous;

    for (final token in tokens) {
      if (token.type == TokenType.binaryOperator) {
        buffer.write(' ${token.value} ');
      } else {
        if (previous != null && previous.closesValue && token.opensValue) {
          buffer.write(_implicitMultiplication);
        }
        buffer.write(
          token.type == TokenType.number
              ? _wrapIfNegative(token.value)
              : token.value,
        );
      }
      previous = token;
    }

    if (currentInput.isNotEmpty) {
      if (previous != null && previous.closesValue) {
        buffer.write(_implicitMultiplication);
      }
      buffer.write(
        previous == null ? currentInput : _wrapIfNegative(currentInput),
      );
    }

    return buffer.toString().trim();
  }

  static String _wrapIfNegative(String number) {
    if (!number.startsWith(AppStrings.subtractionSymbol)) return number;
    return '${AppScientificStrings.openParen}$number'
        '${AppScientificStrings.closeParen}';
  }

  static String serializeWithClosedParens(
    List<ExpressionToken> tokens,
    String currentInput,
  ) {
    final expression = serialize(tokens, currentInput);
    final unclosedCount = tokens.unclosedParenCount;
    if (unclosedCount <= 0) {
      return expression;
    }
    return expression + AppScientificStrings.closeParen * unclosedCount;
  }
}
