import 'package:calculator_05122025/domain/enums/imc_classification.dart';
import 'package:calculator_05122025/presentation/imc/imc_classification_color_extension.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../../helpers/contrast_ratio.dart';

void main() {
  const minimumTextContrast = 4.5;
  const themes = {
    'claro': (
      AppColors.themeBaseLight,
      AppColors.primaryTextLight,
      AppColors.supportingTextLight,
      AppColors.errorTextLight,
    ),
    'escuro': (
      AppColors.themeBaseDark,
      AppColors.primaryTextDark,
      AppColors.supportingTextDark,
      AppColors.errorTextDark,
    ),
  };

  for (final MapEntry(
        key: name,
        value: (base, primaryText, supportingText, errorText),
      )
      in themes.entries) {
    test('textos de apoio e de erro são legíveis no tema $name', () {
      for (final color in [supportingText, errorText]) {
        expect(
          contrastRatio(color, base),
          greaterThanOrEqualTo(minimumTextContrast),
        );
      }
    });

    for (final classification in ImcClassification.values) {
      test('selo ${classification.name} é legível no tema $name', () {
        final background = Color.alphaBlend(
          classification.color.withValues(alpha: AppColors.imcHighlightAlpha),
          base,
        );
        expect(
          contrastRatio(primaryText, background),
          greaterThanOrEqualTo(minimumTextContrast),
        );
      });
    }
  }
}
