import 'package:calculator_05122025/presentation/imc/widgets/imc_status_dot_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:material_ui/material_ui.dart';

class ImcStatusPillWidget extends StatelessWidget {
  final String label;
  final Color color;

  const ImcStatusPillWidget({
    super.key,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.imcStatusPillPaddingH,
        vertical: AppSizes.imcStatusPillPaddingV,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: AppColors.imcHighlightAlpha),
        borderRadius: BorderRadius.circular(AppSizes.imcStatusPillBorderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ImcStatusDotWidget(color: color),
          const SizedBox(width: AppSizes.imcStatusPillDotSpacing),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: context.primaryTextColor,
                fontWeight: FontWeight.w600,
                fontSize: AppSizes.imcStatusPillFontSize,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
