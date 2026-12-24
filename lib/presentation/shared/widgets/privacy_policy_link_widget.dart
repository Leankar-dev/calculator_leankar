import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/links/external_link_opener.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:material_ui/material_ui.dart';

class PrivacyPolicyLinkWidget extends StatelessWidget {
  const PrivacyPolicyLinkWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final color = context.secondaryTextColor;
    return MergeSemantics(
      child: Semantics(
        link: true,
        child: TextButton(
          onPressed: () =>
              ExternalLinkOpener.open(context, l10n.privacyPolicyUrl),
          style: TextButton.styleFrom(
            foregroundColor: color,
            padding: EdgeInsets.zero,
            alignment: AlignmentDirectional.centerStart,
          ),
          child: Text(
            l10n.privacyPolicyLabel,
            style: TextStyle(
              fontSize: AppSizes.privacyPolicyLinkFontSize,
              fontWeight: FontWeight.w500,
              color: color,
              decoration: TextDecoration.underline,
              decorationColor: color,
            ),
          ),
        ),
      ),
    );
  }
}
