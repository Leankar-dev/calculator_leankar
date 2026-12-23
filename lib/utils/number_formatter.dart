import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:intl/intl.dart';

class NumberFormatter {
  NumberFormatter._();

  static final NumberFormat _thousandsFormatter = NumberFormat(
    '#,##0.########',
    AppStrings.locale,
  );

  static final NumberFormat _integerFormatter = NumberFormat(
    '#,##0',
    AppStrings.locale,
  );

  static const int _scientificMantissaDecimals = 4;

  static const double _maxPlainIntegerMagnitude = 1e21;

  static final RegExp _ambiguousDotPattern = RegExp(
    r'^[+-]?[1-9]\d{0,2}\.\d{3}$',
  );

  static String format(double value) {
    if (value.isNaN) return 'NaN';
    if (value.isInfinite) return value > 0 ? '∞' : '-∞';

    final absValue = value.abs();

    if (absValue > 0 && absValue < AppStrings.scientificThresholdSmall) {
      return _formatScientific(value);
    }

    if (absValue >= AppStrings.scientificThresholdLarge) {
      return _formatScientific(value);
    }

    if (value == value.roundToDouble()) {
      return _integerFormatter.format(value.toInt());
    }

    return _removeTrailingZeros(_thousandsFormatter.format(value));
  }

  static String toCanonicalString(double value) {
    if (value == 0) return AppStrings.initialDisplayValue;

    final isWholeNumber = value == value.roundToDouble();
    if (isWholeNumber && value.abs() < _maxPlainIntegerMagnitude) {
      return value.toStringAsFixed(0);
    }

    return value.toString().replaceAll(
      AppStrings.canonicalDecimalPoint,
      AppStrings.decimalSeparator,
    );
  }

  static String _formatScientific(double value) {
    final parts = value
        .toStringAsExponential(_scientificMantissaDecimals)
        .split('e');
    final mantissa = _removeTrailingZeros(
      parts.first.replaceAll(
        AppStrings.canonicalDecimalPoint,
        AppStrings.decimalSeparator,
      ),
    );
    final exponent = int.parse(parts.last);

    return '${mantissa}e$exponent';
  }

  static String _removeTrailingZeros(String formatted) {
    if (!formatted.contains(AppStrings.decimalSeparator)) {
      return formatted;
    }

    while (formatted.endsWith('0')) {
      formatted = formatted.substring(0, formatted.length - 1);
    }

    if (formatted.endsWith(AppStrings.decimalSeparator)) {
      formatted = formatted.substring(0, formatted.length - 1);
    }

    return formatted;
  }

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
