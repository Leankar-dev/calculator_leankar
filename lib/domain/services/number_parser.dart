import 'package:calculator_05122025/utils/constants/app_strings.dart';

abstract final class NumberParser {
  static final RegExp _ambiguousDotPattern = RegExp(
    r'^[+-]?[1-9]\d{0,2}\.\d{3}$',
  );

  static bool isAmbiguousDotSeparated(String text) =>
      _ambiguousDotPattern.hasMatch(text.trim());

  static double? parse(String text) {
    if (text.isEmpty) return null;

    final cleaned = text.trim();

    if (cleaned.contains('e') || cleaned.contains('E')) {
      return _finiteOrNull(
        double.tryParse(
          cleaned.replaceAll(
            AppStrings.decimalSeparator,
            AppStrings.canonicalDecimalPoint,
          ),
        ),
      );
    }

    if (_looksLikeUnambiguousDotDecimal(cleaned)) {
      return _finiteOrNull(double.tryParse(cleaned));
    }

    final withoutThousands = cleaned.replaceAll(
      AppStrings.thousandsSeparator,
      '',
    );
    return _finiteOrNull(
      double.tryParse(
        withoutThousands.replaceAll(
          AppStrings.decimalSeparator,
          AppStrings.canonicalDecimalPoint,
        ),
      ),
    );
  }

  static double? _finiteOrNull(double? value) {
    if (value == null || !value.isFinite) return null;
    return value;
  }

  static bool _looksLikeUnambiguousDotDecimal(String cleaned) {
    if (cleaned.contains(AppStrings.decimalSeparator)) return false;

    final dotIndex = cleaned.indexOf(AppStrings.canonicalDecimalPoint);
    final hasSingleDot =
        dotIndex != -1 &&
        dotIndex == cleaned.lastIndexOf(AppStrings.canonicalDecimalPoint);
    if (!hasSingleDot) return false;

    final hasDigitsAfterDot = dotIndex < cleaned.length - 1;
    return hasDigitsAfterDot && !isAmbiguousDotSeparated(cleaned);
  }
}
