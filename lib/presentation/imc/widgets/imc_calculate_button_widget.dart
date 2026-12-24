import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ImcCalculateButtonWidget extends StatelessWidget {
  final VoidCallback onPressed;

  const ImcCalculateButtonWidget({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return NeumorphicButton(
      style: NeumorphicStyle(
        depth: AppSizes.imcCalculateButtonDepth,
        intensity: AppSizes.imcCalculateButtonIntensity,
        color: AppColors.imcButton,
        boxShape: NeumorphicBoxShape.roundRect(
          BorderRadius.circular(AppSizes.imcInputBorderRadius),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.imcCalculateButtonPaddingH,
        vertical: AppSizes.imcCalculateButtonPaddingV,
      ),
      onPressed: onPressed,
      child: Text(
        AppLocalizations.of(context).imcCalculateButton,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: AppSizes.imcCalculateButtonFontSize,
          fontWeight: FontWeight.w600,
          color: AppColors.imcButtonLabel,
        ),
      ),
    );
  }
}
