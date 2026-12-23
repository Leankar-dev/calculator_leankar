import 'package:calculator_05122025/domain/enums/operations_type.dart';
import 'package:calculator_05122025/presentation/shared/widgets/first_row_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/last_row_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/number_row_widget.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class CalculatorKeypadWidget extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final VoidCallback onPercentage;
  final VoidCallback onToggleSign;
  final VoidCallback onDecimal;
  final VoidCallback onCalculate;
  final void Function(String) onNumberPressed;
  final void Function(OperationsType) onOperationPressed;

  const CalculatorKeypadWidget({
    super.key,
    required this.onClear,
    required this.onBackspace,
    required this.onPercentage,
    required this.onToggleSign,
    required this.onDecimal,
    required this.onCalculate,
    required this.onNumberPressed,
    required this.onOperationPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FirstRowWidget(
          onClear: onClear,
          onBackspace: onBackspace,
          onPercentage: onPercentage,
          onToggleSign: onToggleSign,
        ),
        NumberRowWidget(
          numbers: const ['7', '8', '9'],
          operation: OperationsType.division,
          operationSymbol: AppStrings.divisionSymbol,
          onNumberPressed: onNumberPressed,
          onOperationPressed: onOperationPressed,
        ),
        NumberRowWidget(
          numbers: const ['4', '5', '6'],
          operation: OperationsType.multiplication,
          operationSymbol: AppStrings.multiplicationSymbol,
          onNumberPressed: onNumberPressed,
          onOperationPressed: onOperationPressed,
        ),
        NumberRowWidget(
          numbers: const ['1', '2', '3'],
          operation: OperationsType.subtraction,
          operationSymbol: AppStrings.subtractionSymbol,
          onNumberPressed: onNumberPressed,
          onOperationPressed: onOperationPressed,
        ),
        LastRowWidget(
          onNumberPressed: onNumberPressed,
          onDecimal: onDecimal,
          onCalculate: onCalculate,
          onOperationPressed: onOperationPressed,
        ),
      ],
    );
  }
}
