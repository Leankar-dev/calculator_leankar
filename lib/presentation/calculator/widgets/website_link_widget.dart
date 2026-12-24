import 'package:calculator_05122025/app/app_scope.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:material_ui/material_ui.dart';

class WebsiteLinkWidget extends StatelessWidget {
  const WebsiteLinkWidget({super.key});

  Future<void> _openWebsite(BuildContext context) async {
    final links = AppScope.of(context).links;
    final messenger = ScaffoldMessenger.of(context);
    final failureMessage = AppLocalizations.of(context).websiteOpenError;
    Navigator.of(context).pop();
    final wasOpened = await links.open(AppStrings.settingsWebsiteUrl);
    if (wasOpened || !messenger.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(failureMessage),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
