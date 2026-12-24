import 'package:calculator_05122025/domain/enums/imc_classification.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';

extension ImcClassificationRangeExtension on ImcClassification {
  static const double _displayStep = 0.1;

  String get formattedRange {
    if (minImc == 0) return '${AppStrings.imcBelowPrefix}${_format(maxImc)}';
    if (maxImc.isInfinite) {
      return '${AppStrings.imcAtLeastPrefix}${_format(minImc)}';
    }
    return '${_format(minImc)}${AppStrings.imcRangeSeparator}'
        '${_format(maxImc - _displayStep)}';
  }

  String _format(double value) => value
      .toStringAsFixed(1)
      .replaceAll(
        AppStrings.canonicalDecimalPoint,
        AppStrings.decimalSeparator,
      );
}
