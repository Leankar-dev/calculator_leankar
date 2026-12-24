import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/settings/settings_view_model.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_languages.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/models/language_option.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class LanguageSelectorWidget extends StatelessWidget {
  final SettingsViewModel viewModel;

  const LanguageSelectorWidget({super.key, required this.viewModel});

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
            l10n.settingsLanguageSection,
            style: TextStyle(
              fontSize: AppSizes.settingsSectionLabelFontSize,
              color: context.mutedTextColor,
              fontWeight: FontWeight.w600,
              letterSpacing: AppSizes.settingsSectionLabelLetterSpacing,
            ),
          ),
          const SizedBox(height: AppSizes.settingsSectionToThemeSpacing),
          ListenableBuilder(
            listenable: viewModel,
            builder: (context, child) {
              return Column(
                children: AppLanguages.options
                    .map(
                      (option) => _LanguageTile(
                        option: option,
                        isSelected: viewModel.locale == option.locale,
                        onTap: () => viewModel.setLocale(option.locale),
                      ),
                    )
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final LanguageOption option;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isSelected,
        child: NeumorphicButton(
          margin: const EdgeInsets.symmetric(
            vertical: AppSizes.settingsLanguageItemSpacing,
          ),
          style: NeumorphicStyle(
            depth: isSelected
                ? -AppSizes.drawerItemDepth
                : AppSizes.drawerItemDepth,
            intensity: AppSizes.drawerItemIntensity,
            boxShape: NeumorphicBoxShape.roundRect(
              const BorderRadius.all(
                Radius.circular(AppSizes.settingsCardBorderRadius / 2),
              ),
            ),
          ),
          onPressed: onTap,
          child: Row(
            children: [
              ExcludeSemantics(
                child: Text(
                  option.flagEmoji,
                  style: const TextStyle(
                    fontSize: AppSizes.drawerTitleFontSize,
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.drawerItemIconSpacing),
              Text(
                option.nativeName,
                style: TextStyle(
                  fontSize: AppSizes.drawerItemFontSize,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              const Spacer(),
              if (isSelected)
                Icon(
                  Icons.check_circle,
                  color: AppColors.imcNormal,
                  size: AppSizes.drawerItemFontSize + 4,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
