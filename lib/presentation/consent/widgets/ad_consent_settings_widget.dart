import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class AdConsentSettingsWidget extends StatelessWidget {
  final AdConsentViewModel viewModel;

  const AdConsentSettingsWidget({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Neumorphic(
      style: NeumorphicStyle(
        depth: AppSizes.settingsCardDepth,
        intensity: AppSizes.settingsCardIntensity,
        boxShape: NeumorphicBoxShape.roundRect(
          const BorderRadius.all(
            Radius.circular(AppSizes.settingsCardBorderRadius),
          ),
        ),
      ),
      padding: const EdgeInsets.all(AppSizes.settingsCardPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsAdsSection,
            style: TextStyle(
              fontSize: AppSizes.settingsSectionLabelFontSize,
              color: context.mutedTextColor,
              fontWeight: FontWeight.w600,
              letterSpacing: AppSizes.settingsSectionLabelLetterSpacing,
            ),
          ),
          const SizedBox(height: AppSizes.settingsSectionToThemeSpacing),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.settingsAdsConsentTitle,
                      style: const TextStyle(
                        fontSize: AppSizes.drawerItemFontSize,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(
                      height: AppSizes.settingsAdsTitleToDescriptionSpacing,
                    ),
                    Text(
                      l10n.settingsAdsConsentDescription,
                      style: TextStyle(
                        fontSize: AppSizes.settingsAdsDescriptionFontSize,
                        color: context.mutedTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSizes.settingsAdsTextToSwitchSpacing),
              ListenableBuilder(
                listenable: viewModel,
                builder: (context, child) {
                  return NeumorphicSwitch(
                    key: const ValueKey('ad_consent_switch'),
                    value: viewModel.state.canRequestAds,
                    onChanged: viewModel.submitUserChoice,
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
