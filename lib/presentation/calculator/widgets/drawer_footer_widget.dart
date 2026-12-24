import 'package:calculator_05122025/presentation/calculator/widgets/website_link_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:material_ui/material_ui.dart';

class DrawerFooterWidget extends StatelessWidget {
  const DrawerFooterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSizes.drawerDeveloperLogoMaxWidth,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              AppSizes.drawerDeveloperLogoBorderRadius,
            ),
            child: ColoredBox(
              color: AppColors.developerLogoBackground,
              child: AspectRatio(
                aspectRatio: AppSizes.drawerDeveloperLogoAspectRatio,
                child: Image.asset(
                  AppStrings.developerLogoAssetPath,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  semanticLabel: AppStrings.settingsDeveloperName,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.drawerWebsiteSpacing),
        const WebsiteLinkWidget(),
      ],
    );
  }
}
