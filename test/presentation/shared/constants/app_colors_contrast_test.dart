import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/contrast_ratio.dart';

void main() {
  const minimumTextContrast = 4.5;
  const greyTexts = {
    'secundário claro': (
      AppColors.secondaryTextLight,
      AppColors.themeBaseLight,
    ),
    'secundário escuro': (AppColors.secondaryTextDark, AppColors.themeBaseDark),
    'discreto claro': (AppColors.mutedTextLight, AppColors.themeBaseLight),
    'discreto escuro': (AppColors.mutedTextDark, AppColors.themeBaseDark),
  };

  for (final MapEntry(key: name, value: (text, base)) in greyTexts.entries) {
    test('cinza $name é legível sobre a base', () {
      expect(
        contrastRatio(text, base),
        greaterThanOrEqualTo(minimumTextContrast),
      );
    });
  }

  test('cinza secundário claro é legível sobre o visor', () {
    final display = Color.alphaBlend(
      AppColors.operationButton.withValues(alpha: AppColors.colorAlpha),
      AppColors.themeBaseLight,
    );

    expect(
      contrastRatio(AppColors.secondaryTextLight, display),
      greaterThanOrEqualTo(minimumTextContrast),
    );
  });
}
