import 'package:calculator_05122025/domain/enums/imc_classification.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:material_ui/material_ui.dart';

extension ImcClassificationColorExtension on ImcClassification {
  Color get color => switch (this) {
    ImcClassification.underweight => AppColors.imcUnderweight,
    ImcClassification.normal => AppColors.imcNormal,
    ImcClassification.overweight => AppColors.imcOverweight,
    ImcClassification.obesityI => AppColors.imcObesityI,
    ImcClassification.obesityII => AppColors.imcObesityII,
    ImcClassification.obesityIII => AppColors.imcObesityIII,
  };
}
