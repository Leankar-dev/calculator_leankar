import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:material_ui/material_ui.dart';

class ImcMetricWidget extends StatelessWidget {
  final String label;
  final String value;

  const ImcMetricWidget({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppSizes.imcMetricLabelFontSize,
              color: context.supportingTextColor,
            ),
          ),
          const SizedBox(height: AppSizes.imcMetricSpacing),
          Text(
            value,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppSizes.imcMetricValueFontSize,
              fontWeight: FontWeight.w600,
              color: context.primaryTextColor,
            ),
          ),
        ],
      ),
    );
  }
}
