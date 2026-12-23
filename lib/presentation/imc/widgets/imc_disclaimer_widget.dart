import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:flutter/widgets.dart';

class ImcDisclaimerWidget extends StatelessWidget {
  const ImcDisclaimerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      AppLocalizations.of(context).imcDisclaimer,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: AppSizes.imcDisclaimerFontSize,
        color: context.secondaryTextColor,
      ),
    );
  }
}
