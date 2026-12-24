import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:material_ui/material_ui.dart';

class ImcErrorMessageWidget extends StatelessWidget {
  final String message;

  const ImcErrorMessageWidget({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline,
            size: AppSizes.imcErrorIconSize,
            color: context.errorTextColor,
          ),
          const SizedBox(width: AppSizes.imcErrorIconSpacing),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: context.errorTextColor,
                fontSize: AppSizes.imcErrorFontSize,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
