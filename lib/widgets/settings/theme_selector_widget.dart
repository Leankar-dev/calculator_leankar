import 'package:calculator_05122025/controllers/settings_controller.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/utils/constants/app_sizes.dart';
import 'package:calculator_05122025/utils/extensions/theme_colors_extension.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ThemeSelectorWidget extends StatelessWidget {
  final SettingsController controller;

  const ThemeSelectorWidget({super.key, required this.controller});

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
            l10n.settingsAppearanceSection,
            style: TextStyle(
              fontSize: AppSizes.settingsSectionLabelFontSize,
              color: context.mutedTextColor,
              fontWeight: FontWeight.w600,
              letterSpacing: AppSizes.settingsSectionLabelLetterSpacing,
            ),
          ),
          const SizedBox(height: AppSizes.settingsSectionToThemeSpacing),
          ListenableBuilder(
            listenable: controller,
            builder: (context, child) {
              return LayoutBuilder(
                builder: (context, constraints) => _ThemeSegments(
                  selectedMode: controller.themeMode,
                  showIcons:
                      constraints.maxWidth >=
                      AppSizes.settingsThemeIconsMinWidth,
                  onModeSelected: controller.setThemeMode,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ThemeSegments extends StatelessWidget {
  final ThemeMode selectedMode;
  final bool showIcons;
  final ValueChanged<ThemeMode> onModeSelected;

  const _ThemeSegments({
    required this.selectedMode,
    required this.showIcons,
    required this.onModeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedButton<ThemeMode>(
      showSelectedIcon: showIcons,
      segments: [
        for (final (mode, label, icon) in [
          (
            ThemeMode.system,
            l10n.themeOptionSystem,
            Icons.brightness_auto_outlined,
          ),
          (
            ThemeMode.light,
            l10n.themeOptionLight,
            Icons.light_mode_outlined,
          ),
          (ThemeMode.dark, l10n.themeOptionDark, Icons.dark_mode_outlined),
        ])
          ButtonSegment<ThemeMode>(
            value: mode,
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1, softWrap: false),
            ),
            icon: showIcons ? Icon(icon) : null,
          ),
      ],
      selected: {selectedMode},
      onSelectionChanged: (modes) => onModeSelected(modes.first),
    );
  }
}
