import 'package:calculator_05122025/app/app_scope.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/consent/widgets/ad_consent_settings_widget.dart';
import 'package:calculator_05122025/presentation/settings/widgets/app_info_card_widget.dart';
import 'package:calculator_05122025/presentation/settings/widgets/language_selector_widget.dart';
import 'package:calculator_05122025/presentation/settings/widgets/theme_selector_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/widgets/app_back_button_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/app_bar_title_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/centered_content_widget.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dependencies = AppScope.of(context);
    final settings = dependencies.settings;
    final adConsent = dependencies.adConsent;
    return Scaffold(
      backgroundColor: NeumorphicTheme.baseColor(context),
      appBar: NeumorphicAppBar(
        leading: const AppBackButtonWidget(),
        title: AppBarTitleWidget(text: l10n.settingsPageTitle),
        centerTitle: true,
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
                ThemeSelectorWidget(viewModel: settings),
                const SizedBox(height: AppSizes.settingsSectionSpacing),
                LanguageSelectorWidget(viewModel: settings),
                const SizedBox(height: AppSizes.settingsSectionSpacing),
                if (adConsent.isPlatformSupported) ...[
                  AdConsentSettingsWidget(
                    viewModel: adConsent,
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
        child: Image.asset(
          AppStrings.logoAssetPath,
          width: AppSizes.settingsLogoWidth,
          height: AppSizes.settingsLogoHeight,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
