import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class AppBackButtonWidget extends StatelessWidget {
  const AppBackButtonWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return NeumorphicButton(
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.of(context).pop(),
      style: const NeumorphicStyle(
        boxShape: NeumorphicBoxShape.circle(),
        depth: AppSizes.appBarMenuButtonDepth,
        intensity: AppSizes.appBarMenuButtonIntensity,
      ),
      padding: const EdgeInsets.all(AppSizes.appBarMenuButtonPadding),
      child: Icon(
        Icons.arrow_back_ios_new,
        color: context.primaryTextColor,
      ),
    );
  }
}
