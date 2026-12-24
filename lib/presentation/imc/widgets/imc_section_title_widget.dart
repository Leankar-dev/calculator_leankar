import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:material_ui/material_ui.dart';

class ImcSectionTitleWidget extends StatelessWidget {
  final String text;

  const ImcSectionTitleWidget({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: AppSizes.imcSectionTitleFontSize,
          fontWeight: FontWeight.w600,
          letterSpacing: AppSizes.imcSectionTitleLetterSpacing,
          color: context.supportingTextColor,
        ),
      ),
    );
  }
}
