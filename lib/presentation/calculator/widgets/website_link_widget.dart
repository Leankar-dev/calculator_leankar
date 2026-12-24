import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/links/external_link_opener.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:material_ui/material_ui.dart';

class WebsiteLinkWidget extends StatelessWidget {
  const WebsiteLinkWidget({super.key});

  Future<void> _openWebsite(BuildContext context) async {
    final opening = ExternalLinkOpener.open(
      context,
      AppStrings.settingsWebsiteUrl,
    );
    Navigator.of(context).pop();
    await opening;
  }

  @override
  Widget build(BuildContext context) {
    final color = context.secondaryTextColor;
    return Semantics(
      link: true,
      child: TextButton.icon(
        onPressed: () => _openWebsite(context),
        style: TextButton.styleFrom(foregroundColor: color),
        icon: const Icon(
          Icons.language,
          size: AppSizes.drawerWebsiteIconSize,
        ),
        label: Text(
          AppStrings.settingsWebsiteUrl,
          style: TextStyle(
            fontSize: AppSizes.drawerWebsiteFontSize,
            fontWeight: FontWeight.w500,
            color: color,
            decoration: TextDecoration.underline,
            decorationColor: color,
          ),
        ),
      ),
    );
  }
}
