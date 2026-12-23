import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class CalculatorFooterWidget extends StatelessWidget {
  const CalculatorFooterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSizes.footerBottomPadding,
      ),
      child: Text(
        AppStrings.settingsWebsiteUrl,
        style: TextStyle(
          fontSize: AppSizes.footerFontSize,
          color: context.secondaryTextColor,
        ),
      ),
    );
  }
}
