import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class DrawerHeaderWidget extends StatelessWidget {
  const DrawerHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSizes.drawerHeaderPaddingV,
      ),
      child: Row(
        children: [
          Neumorphic(
            style: NeumorphicStyle(
              boxShape: NeumorphicBoxShape.roundRect(
                BorderRadius.circular(AppSizes.drawerLogoBorderRadius),
              ),
              depth: AppSizes.drawerLogoDepth,
              intensity: AppSizes.drawerLogoIntensity,
            ),
            child: Image.asset(
              AppStrings.logoAssetPath,
              width: AppSizes.drawerLogoWidth,
              height: AppSizes.drawerLogoHeight,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: AppSizes.drawerLogoTitleSpacing),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppStrings.appName,
                    style: TextStyle(
                      fontSize: AppSizes.drawerTitleFontSize,
                      fontWeight: FontWeight.w700,
                      color: context.primaryTextColor,
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.drawerTaglineSpacing),
                Text(
                  AppLocalizations.of(context).splashTagline,
                  style: TextStyle(
                    fontSize: AppSizes.drawerTaglineFontSize,
                    color: context.secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
