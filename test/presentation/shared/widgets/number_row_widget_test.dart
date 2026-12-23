import 'package:calculator_05122025/domain/enums/operations_type.dart';
import 'package:calculator_05122025/presentation/shared/widgets/number_row_widget.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/l10n_test_app.dart';

void main() {
  Widget createTestWidget({
    List<String> numbers = const ['7', '8', '9'],
    OperationsType operation = OperationsType.multiplication,
    String? operationSymbol,
    void Function(String)? onNumberPressed,
    void Function(OperationsType)? onOperationPressed,
  }) {
    return L10nTestApp(
      child: Scaffold(
        body: Row(
          children: [
            Expanded(
              child: NumberRowWidget(
                numbers: numbers,
                operation: operation,
                operationSymbol:
                    operationSymbol ?? AppStrings.multiplicationSymbol,
                onNumberPressed: onNumberPressed ?? (_) {},
                onOperationPressed: onOperationPressed ?? (_) {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  group('NumberRowWidget', () {
    testWidgets('deve exibir todos os números da lista', (tester) async {
      await tester.pumpWidget(
        createTestWidget(numbers: ['7', '8', '9']),
      );

      expect(find.text('7'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
    });

    testWidgets('deve exibir botão de operação', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          operation: OperationsType.division,
          operationSymbol: AppStrings.divisionSymbol,
        ),
      );

      expect(find.text(AppStrings.divisionSymbol), findsOneWidget);
    });

    testWidgets('deve chamar onNumberPressed com número correto', (
      tester,
    ) async {
      String? pressed;

      await tester.pumpWidget(
        createTestWidget(
          numbers: ['4', '5', '6'],
          onNumberPressed: (n) => pressed = n,
        ),
      );

      await tester.tap(find.text('5'));
      await tester.pumpAndSettle();

      expect(pressed, '5');
    });

    testWidgets('deve chamar onOperationPressed com operação correta', (
      tester,
    ) async {
      OperationsType? pressed;

      await tester.pumpWidget(
        createTestWidget(
          operation: OperationsType.subtraction,
          operationSymbol: AppStrings.subtractionSymbol,
          onOperationPressed: (op) => pressed = op,
        ),
      );

      await tester.tap(find.text(AppStrings.subtractionSymbol));
      await tester.pumpAndSettle();

      expect(pressed, OperationsType.subtraction);
    });

    testWidgets('deve renderizar texto de cada número e operação', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(
          numbers: ['1', '2', '3'],
          operation: OperationsType.addition,
          operationSymbol: AppStrings.additionSymbol,
        ),
      );

      expect(find.text('1'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text(AppStrings.additionSymbol), findsOneWidget);
    });
  });
}
