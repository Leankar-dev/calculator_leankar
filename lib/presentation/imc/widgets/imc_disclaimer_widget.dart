import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:material_ui/material_ui.dart';

class ImcDisclaimerWidget extends StatelessWidget {
  const ImcDisclaimerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.info_outline,
          size: AppSizes.imcDisclaimerIconSize,
          color: context.supportingTextColor,
        ),
        const SizedBox(width: AppSizes.imcDisclaimerIconSpacing),
        Expanded(
          child: Text(
            AppLocalizations.of(context).imcDisclaimer,
            style: TextStyle(
              fontSize: AppSizes.imcDisclaimerFontSize,
              color: context.supportingTextColor,
            ),
          ),
        ),
      ],
    );
  }
}
