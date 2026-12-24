import 'dart:math' as math;

import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:flutter/widgets.dart';

class ResponsiveUtils {
  static double _getScaleFactor(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final clampedWidth = width.clamp(
      AppSizes.minWidth,
      AppSizes.maxCalculatorWidth,
    );
    return clampedWidth / AppSizes.baseWidth;
  }

  static double getDisplayHeight(BuildContext context) {
    final scale = _getScaleFactor(context);
    final isLandscape = ResponsiveUtils.isLandscape(context);
    if (isLandscape) {
      return (AppSizes.displayHeightLandscape * scale).clamp(
        AppSizes.displayHeightLandscapeMin,
        AppSizes.displayHeightLandscapeMax,
      );
    }
    return (AppSizes.displayHeightPortrait * scale).clamp(
      AppSizes.displayHeightMin,
      AppSizes.displayHeightMax,
    );
  }

  static double getDisplayFontSize(BuildContext context) {
    final scale = _getScaleFactor(context);
    return (AppSizes.displayFontSize * scale).clamp(
      AppSizes.displayFontSizeMin,
      AppSizes.displayFontSizeMax,
    );
  }

  static double getExpressionFontSize(BuildContext context) {
    final scale = _getScaleFactor(context);
    return (AppSizes.expressionFontSize * scale).clamp(
      AppSizes.expressionFontSizeMin,
      AppSizes.expressionFontSizeMax,
    );
  }

  static double getButtonFontSize(BuildContext context) {
    final scale = _getScaleFactor(context);
    final isLandscape = ResponsiveUtils.isLandscape(context);
    if (isLandscape) {
      return (AppSizes.buttonFontSizeLandscape * scale).clamp(
        AppSizes.buttonFontSizeLandscapeMin,
        AppSizes.buttonFontSizeLandscapeMax,
      );
    }
    return (AppSizes.buttonFontSizePortrait * scale).clamp(
      AppSizes.buttonFontSizeMin,
      AppSizes.buttonFontSizeMax,
    );
  }

  static double getButtonPadding(BuildContext context) {
    final scale = _getScaleFactor(context);
    final isLandscape = ResponsiveUtils.isLandscape(context);
    if (isLandscape) {
      return (AppSizes.buttonPaddingLandscape * scale).clamp(
        AppSizes.buttonPaddingLandscapeMin,
        AppSizes.buttonPaddingLandscapeMax,
      );
    }
    return (AppSizes.buttonPaddingPortrait * scale).clamp(
      AppSizes.buttonPaddingMin,
      AppSizes.buttonPaddingMax,
    );
  }

  static double getButtonSpacing(BuildContext context) {
    final scale = _getScaleFactor(context);
    return (AppSizes.buttonSpacing * scale).clamp(
      AppSizes.buttonSpacingMin,
      AppSizes.buttonSpacingMax,
    );
  }

  static double? getFittedKeypadRowHeight(
    BuildContext context, {
    required double availableHeight,
    required int rowCount,
  }) {
    final labelHeight =
        MediaQuery.textScalerOf(context).scale(getButtonFontSize(context)) *
        AppSizes.buttonLineHeightFactor;
    final naturalHeight =
        labelHeight +
        2 * (getButtonPadding(context) + getButtonSpacing(context));
    final fittedHeight = availableHeight / rowCount;
    if (fittedHeight >= naturalHeight) return null;

    final minHeight = math.max(
      AppSizes.compactKeypadMinRowHeight,
      labelHeight +
          2 * (AppSizes.compactButtonPadding + AppSizes.compactButtonSpacing),
    );
    return math.max(fittedHeight, minHeight);
  }

  static double getSplashTitleFontSize(BuildContext context) {
    final scale = _getScaleFactor(context);
    return (AppSizes.splashTitleFontSize * scale).clamp(
      AppSizes.splashTitleFontSizeMin,
      AppSizes.splashTitleFontSizeMax,
    );
  }

  static double getSplashTaglineFontSize(BuildContext context) {
    final scale = _getScaleFactor(context);
    return (AppSizes.splashTaglineFontSize * scale).clamp(
      AppSizes.splashTaglineFontSizeMin,
      AppSizes.splashTaglineFontSizeMax,
    );
  }

  static double getSplashTaglineMaxWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width.clamp(
      AppSizes.minWidth,
      AppSizes.maxCalculatorWidth,
    );
    return width * AppSizes.splashTaglineMaxWidthFactor;
  }

  static double getMaxCalculatorWidth() {
    return AppSizes.maxCalculatorWidth;
  }

  static bool isLandscape(BuildContext context) {
    return MediaQuery.orientationOf(context) == Orientation.landscape;
  }

  static bool isTablet(BuildContext context) {
    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    return shortestSide >= AppSizes.tabletBreakpoint;
  }
}
