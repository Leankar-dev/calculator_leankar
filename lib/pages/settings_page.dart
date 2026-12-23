import 'package:calculator_05122025/controllers/ad_consent_controller.dart';
import 'package:calculator_05122025/controllers/settings_controller.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/utils/ad_platform_support.dart';
import 'package:calculator_05122025/utils/constants/app_sizes.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:calculator_05122025/widgets/app_back_button_widget.dart';
import 'package:calculator_05122025/widgets/app_bar_title_widget.dart';
import 'package:calculator_05122025/widgets/centered_content_widget.dart';
import 'package:calculator_05122025/widgets/settings/ad_consent_settings_widget.dart';
import 'package:calculator_05122025/widgets/settings/app_info_card_widget.dart';
import 'package:calculator_05122025/widgets/settings/language_selector_widget.dart';
import 'package:calculator_05122025/widgets/settings/theme_selector_widget.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class SettingsPage extends StatelessWidget {
  final SettingsController controller;
  final AdConsentController? adConsentController;

  const SettingsPage({
    super.key,
    required this.controller,
    this.adConsentController,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: NeumorphicTheme.baseColor(context),
      appBar: NeumorphicAppBar(
        leading: const AppBackButtonWidget(),
        title: AppBarTitleWidget(text: l10n.settingsPageTitle),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.settingsBodyPadding),
          child: CenteredContentWidget(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _AppLogoSection(),
                const SizedBox(height: AppSizes.settingsLogoToSectionSpacing),
                ThemeSelectorWidget(controller: controller),
                const SizedBox(height: AppSizes.settingsSectionSpacing),
                LanguageSelectorWidget(controller: controller),
                const SizedBox(height: AppSizes.settingsSectionSpacing),
                if (AdPlatformSupport.isSupported) ...[
                  AdConsentSettingsWidget(
                    controller:
                        adConsentController ?? AdConsentController.instance,
                  ),
                  const SizedBox(height: AppSizes.settingsSectionSpacing),
                ],
                const AppInfoCardWidget(),
                const SizedBox(height: AppSizes.settingsBottomSpacing),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AppLogoSection extends StatelessWidget {
  const _AppLogoSection();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Neumorphic(
        style: NeumorphicStyle(
          shape: NeumorphicShape.convex,
          boxShape: NeumorphicBoxShape.roundRect(
            BorderRadius.circular(AppSizes.settingsLogoBorderRadius),
          ),
          depth: AppSizes.settingsLogoDepth,
          intensity: AppSizes.settingsLogoIntensity,
          lightSource: LightSource.topLeft,
          color: NeumorphicTheme.baseColor(context),
        ),
        padding: const EdgeInsets.all(AppSizes.settingsLogoPadding),
        child: Image.asset(
          AppStrings.logoAssetPath,
          height: AppSizes.settingsLogoHeight,
        ),
      ),
    );
  }
}
