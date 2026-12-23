import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

abstract final class AppTheme {
  static const NeumorphicThemeData light = NeumorphicThemeData(
    baseColor: AppColors.themeBaseLight,
    defaultTextColor: AppColors.primaryTextLight,
    lightSource: LightSource.topLeft,
    depth: AppSizes.appThemeDepthLight,
    intensity: AppSizes.appThemeIntensityLight,
  );

  static const NeumorphicThemeData dark = NeumorphicThemeData(
    baseColor: AppColors.themeBaseDark,
    defaultTextColor: AppColors.primaryTextDark,
    lightSource: LightSource.topLeft,
    depth: AppSizes.appThemeDepthDark,
    intensity: AppSizes.appThemeIntensityDark,
  );
}
