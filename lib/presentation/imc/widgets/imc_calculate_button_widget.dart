import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ImcCalculateButtonWidget extends StatelessWidget {
  final VoidCallback onPressed;

  const ImcCalculateButtonWidget({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return NeumorphicButton(
      style: const NeumorphicStyle(
        depth: AppSizes.imcCalculateButtonDepth,
        intensity: AppSizes.imcCalculateButtonIntensity,
        color: AppColors.equalsButton,
        boxShape: NeumorphicBoxShape.stadium(),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.imcCalculateButtonPaddingH,
        vertical: AppSizes.imcCalculateButtonPaddingV,
      ),
      onPressed: onPressed,
      child: Text(
        l10n.imcCalculateButton,
        style: const TextStyle(
          fontSize: AppSizes.imcCalculateButtonFontSize,
          fontWeight: FontWeight.bold,
          color: AppColors.imcButtonLabel,
        ),
      ),
    );
  }
}
