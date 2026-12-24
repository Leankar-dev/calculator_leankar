import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

extension ThemeColorsExtension on BuildContext {
  Color get primaryTextColor => NeumorphicTheme.defaultTextColor(this);

  Color get secondaryTextColor => _usesDarkTheme
      ? AppColors.secondaryTextDark
      : AppColors.secondaryTextLight;

  Color get supportingTextColor => _usesDarkTheme
      ? AppColors.supportingTextDark
      : AppColors.supportingTextLight;

  Color get errorTextColor =>
      _usesDarkTheme ? AppColors.errorTextDark : AppColors.errorTextLight;

  Color get imcAccentColor =>
      _usesDarkTheme ? AppColors.imcAccentDark : AppColors.imcAccentLight;

  Color get mutedTextColor =>
      _usesDarkTheme ? AppColors.mutedTextDark : AppColors.mutedTextLight;

  Color get mutedIconColor =>
      _usesDarkTheme ? AppColors.mutedIconDark : AppColors.mutedIconLight;

  Color get disabledContentColor => _usesDarkTheme
      ? AppColors.disabledContentDark
      : AppColors.disabledContentLight;

  bool get _usesDarkTheme => NeumorphicTheme.isUsingDark(this);
}
