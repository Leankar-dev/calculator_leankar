import 'dart:math' as math;

import 'package:calculator_05122025/domain/constants/imc_limits.dart';
import 'package:calculator_05122025/domain/enums/imc_classification.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';

class ImcResult {
  static const int _tenthsPerUnit = 10;
  static const double _smallestDisplayedWeight = 0.1;
  static const double _rangeRoundingTolerance = 1e-9;

  final double weightKg;
  final double heightCm;
  final double imc;
  final ImcClassification classification;
  final DateTime calculatedAt;

  const ImcResult({
    required this.weightKg,
    required this.heightCm,
    required this.imc,
    required this.classification,
    required this.calculatedAt,
  });

  factory ImcResult.calculate({
    required double weightKg,
    required double heightCm,
  }) {
    final heightM = heightCm / 100.0;
    final rawImc = weightKg / (heightM * heightM);
    final roundedImc = double.parse(rawImc.toStringAsFixed(2));
    return ImcResult(
      weightKg: weightKg,
      heightCm: heightCm,
      imc: roundedImc,
      classification: ImcClassification.fromImc(_roundToTenth(roundedImc)),
      calculatedAt: DateTime.now().toUtc(),
    );
  }

  static double _roundToTenth(double value) =>
      double.parse(value.toStringAsFixed(1));

  String get formattedImc => imc
      .toStringAsFixed(1)
      .replaceAll(
        AppStrings.canonicalDecimalPoint,
        AppStrings.decimalSeparator,
      );

  String get formattedWeight =>
      '${weightKg.toStringAsFixed(1).replaceAll(
        AppStrings.canonicalDecimalPoint,
        AppStrings.decimalSeparator,
      )} ${AppStrings.imcWeightUnit}';

  String get formattedHeight =>
      '${heightCm.toStringAsFixed(0)} ${AppStrings.imcHeightUnit}';

  double get idealWeightMin {
    final tenths = _weightTenthsForImc(ImcLimits.healthyImcLowerBound);
    return (tenths - _rangeRoundingTolerance).ceil() / _tenthsPerUnit;
  }

  double get idealWeightMax {
    final tenths = _weightTenthsForImc(ImcLimits.healthyImcUpperBound);
    return (tenths + _rangeRoundingTolerance).floor() / _tenthsPerUnit;
  }

  double _weightTenthsForImc(double targetImc) {
    final heightM = heightCm / 100.0;
    return targetImc * heightM * heightM * _tenthsPerUnit;
  }

  double get idealWeightDifference {
    if (classification == ImcClassification.normal) return 0.0;

    if (classification == ImcClassification.underweight) {
      return -_displayableDifference(idealWeightMin - weightKg);
    }
    return _displayableDifference(weightKg - idealWeightMax);
  }

  double _displayableDifference(double differenceKg) =>
      math.max(_roundToTenth(differenceKg), _smallestDisplayedWeight);

  String get formattedIdealWeightRange {
    final min = idealWeightMin
        .toStringAsFixed(1)
        .replaceAll(
          AppStrings.canonicalDecimalPoint,
          AppStrings.decimalSeparator,
        );
    final max = idealWeightMax
        .toStringAsFixed(1)
        .replaceAll(
          AppStrings.canonicalDecimalPoint,
          AppStrings.decimalSeparator,
        );
    return '$min${AppStrings.imcRangeSeparator}$max ${AppStrings.imcWeightUnit}';
  }

  String get formattedIdealWeightDifference {
    final diff = idealWeightDifference;
    if (diff == 0.0) return '';
    final absStr = diff
        .abs()
        .toStringAsFixed(1)
        .replaceAll(
          AppStrings.canonicalDecimalPoint,
          AppStrings.decimalSeparator,
        );
    final sign = diff > 0
        ? AppStrings.additionSymbol
        : AppStrings.subtractionSymbol;
    return '$sign$absStr ${AppStrings.imcWeightUnit}';
  }
}
