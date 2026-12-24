import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:material_ui/material_ui.dart';

class ImcDetailRowWidget extends StatelessWidget {
  final String label;
  final Widget trailing;

  const ImcDetailRowWidget({
    super.key,
    required this.label,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSizes.imcDetailRowSpacing,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: AppSizes.imcDetailFontSize,
              color: context.supportingTextColor,
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
