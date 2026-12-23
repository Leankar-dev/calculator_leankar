import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/widgets/button_widget.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class FirstRowWidget extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final VoidCallback onPercentage;
  final VoidCallback? onToggleSign;

  const FirstRowWidget({
    super.key,
    required this.onClear,
    required this.onBackspace,
    required this.onPercentage,
    this.onToggleSign,
  });

  @override
  Widget build(BuildContext context) {
    final onToggleSign = this.onToggleSign;
    return Row(
      children: [
        ButtonWidget(
          text: AppStrings.clearButtonText,
          onPressed: onClear,
          color: AppColors.clearButton,
        ),
        ButtonWidget(
          text: AppStrings.backspaceSymbol,
          onPressed: onBackspace,
          color: AppColors.backspaceButton,
        ),
        ButtonWidget(
          text: AppStrings.percentSymbol,
          onPressed: onPercentage,
          color: AppColors.operationButton,
        ),
        if (onToggleSign != null)
          ButtonWidget(
            text: AppStrings.toggleSignSymbol,
            onPressed: onToggleSign,
            color: AppColors.operationButton,
          ),
      ],
    );
  }
}
