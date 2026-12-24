import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/widgets/calculator_display_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/fitted_keypad_widget.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class PortraitLayoutWidget extends StatelessWidget {
  final String displayText;
  final String expressionDisplay;
  final Widget keypad;
  final int? fittedRowCount;

  const PortraitLayoutWidget({
    super.key,
    required this.displayText,
    required this.expressionDisplay,
    required this.keypad,
    this.fittedRowCount,
  });

  @override
  Widget build(BuildContext context) {
    final fittedRowCount = this.fittedRowCount;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.layoutOuterPadding,
      ),
      child: Column(
        children: [
          CalculatorDisplayWidget(
            displayText: displayText,
            expressionDisplay: expressionDisplay,
          ),
          const SizedBox(height: AppSizes.portraitSectionSpacing),
          Expanded(
            child: fittedRowCount == null
                ? SingleChildScrollView(child: keypad)
                : FittedKeypadWidget(rowCount: fittedRowCount, keypad: keypad),
          ),
        ],
      ),
    );
  }
}
