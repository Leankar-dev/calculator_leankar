import 'package:calculator_05122025/domain/enums/operations_type.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/widgets/button_widget.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class NumberRowWidget extends StatelessWidget {
  final List<String> numbers;
  final OperationsType operation;
  final String operationSymbol;
  final void Function(String) onNumberPressed;
  final void Function(OperationsType) onOperationPressed;

  const NumberRowWidget({
    super.key,
    required this.numbers,
    required this.operation,
    required this.operationSymbol,
    required this.onNumberPressed,
    required this.onOperationPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...numbers.map(
          (number) => ButtonWidget(
            text: number,
            onPressed: () => onNumberPressed(number),
          ),
        ),
        ButtonWidget(
          text: operationSymbol,
          onPressed: () => onOperationPressed(operation),
          color: AppColors.operationButton,
        ),
      ],
    );
  }
}
