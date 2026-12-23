import 'package:calculator_05122025/domain/enums/angle_mode.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/l10n/angle_mode_l10n_extension.dart';
import 'package:calculator_05122025/presentation/shared/widgets/button_widget.dart';
import 'package:calculator_05122025/utils/constants/app_scientific_strings.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ScientificModeRowWidget extends StatelessWidget {
  final AngleMode angleMode;
  final bool isShiftActive;
  final VoidCallback onToggleAngleMode;
  final VoidCallback onToggleShift;
  final VoidCallback onLockShift;
  final VoidCallback onPi;
  final VoidCallback onEuler;

  const ScientificModeRowWidget({
    super.key,
    required this.angleMode,
    required this.isShiftActive,
    required this.onToggleAngleMode,
    required this.onToggleShift,
    required this.onLockShift,
    required this.onPi,
    required this.onEuler,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        ButtonWidget(
          key: const ValueKey('scientific_angle_mode'),
          text: angleMode.localizedLabel(l10n),
          semanticLabel: l10n.semanticAngleModeToggle,
          onPressed: onToggleAngleMode,
          color: AppColors.operationButton,
        ),
        ButtonWidget(
          key: const ValueKey('scientific_shift'),
          text: AppScientificStrings.shift,
          onPressed: onToggleShift,
          onLongPress: onLockShift,
          color: isShiftActive ? AppColors.scientificShiftActive : null,
        ),
        ButtonWidget(
          key: const ValueKey('scientific_pi'),
          text: AppScientificStrings.pi,
          onPressed: onPi,
          color: AppColors.scientificConstant,
        ),
        ButtonWidget(
          key: const ValueKey('scientific_euler'),
          text: AppScientificStrings.euler,
          onPressed: onEuler,
          color: AppColors.scientificConstant,
        ),
      ],
    );
  }
}
