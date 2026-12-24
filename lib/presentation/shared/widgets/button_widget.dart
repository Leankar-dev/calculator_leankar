import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/l10n/button_semantic_label_l10n_extension.dart';
import 'package:calculator_05122025/presentation/shared/layout/compact_keypad_scope.dart';
import 'package:calculator_05122025/presentation/shared/layout/responsive_utils.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:flutter/services.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ButtonWidget extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? color;
  final VoidCallback? onLongPress;
  final String? semanticLabel;

  const ButtonWidget({
    super.key,
    required this.text,
    required this.onPressed,
    this.color,
    this.onLongPress,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final baseColor = NeumorphicTheme.baseColor(context);
    final bool hasCustomColor = color != null;
    final buttonFontSize = ResponsiveUtils.getButtonFontSize(context);
    final buttonPadding = ResponsiveUtils.getButtonPadding(context);
    final buttonSpacing = ResponsiveUtils.getButtonSpacing(context);

    final compactRowHeight = CompactKeypadScope.maybeRowHeightOf(context);
    final isCompact = compactRowHeight != null;

    return Expanded(
      child: Container(
        height: compactRowHeight,
        padding: EdgeInsets.symmetric(
          horizontal: buttonSpacing,
          vertical: isCompact ? AppSizes.compactButtonSpacing : buttonSpacing,
        ),
        child: Semantics(
          button: true,
          label: semanticLabel ?? l10n.semanticLabelFor(text),
          child: GestureDetector(
            onLongPress: onLongPress,
            child: NeumorphicButton(
              onPressed: () {
                HapticFeedback.lightImpact();
                onPressed();
              },
              style: NeumorphicStyle(
                shape: NeumorphicShape.concave,
                boxShape: NeumorphicBoxShape.roundRect(
                  BorderRadius.circular(AppSizes.buttonBorderRadius),
                ),
                depth: AppSizes.buttonDepth,
                intensity: AppSizes.buttonIntensity,
                surfaceIntensity: AppSizes.buttonSurfaceIntensity,
                color: hasCustomColor
                    ? color!.withValues(alpha: AppColors.colorAlpha)
                    : baseColor,
                lightSource: LightSource.topLeft,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: buttonPadding,
                vertical: isCompact
                    ? AppSizes.compactButtonPadding
                    : buttonPadding,
              ),
              child: Center(
                child: _ButtonLabel(
                  text: text,
                  style: TextStyle(
                    fontSize: buttonFontSize,
                    fontWeight: FontWeight.bold,
                    color: color ?? context.primaryTextColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ButtonLabel extends StatelessWidget {
  final String text;
  final TextStyle style;

  const _ButtonLabel({required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text('', style: style),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(text, style: style, maxLines: 1, softWrap: false),
          ),
        ],
      ),
    );
  }
}
