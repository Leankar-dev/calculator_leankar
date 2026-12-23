import 'package:calculator_05122025/domain/enums/operations_type.dart';
import 'package:calculator_05122025/presentation/calculator/widgets/calculator_keypad_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/calculator_display_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/landscape_layout_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/l10n_test_app.dart';

void main() {
  Widget createTestWidget({
    String displayText = '0',
    String expressionDisplay = '',
    Widget? keypad,
  }) {
    return L10nTestApp(
      child: Scaffold(
        body: LandscapeLayoutWidget(
          displayText: displayText,
          expressionDisplay: expressionDisplay,
          keypad:
              keypad ??
              CalculatorKeypadWidget(
                onClear: () {},
                onBackspace: () {},
                onPercentage: () {},
                onToggleSign: () {},
                onDecimal: () {},
                onCalculate: () {},
                onNumberPressed: (_) {},
                onOperationPressed: (OperationsType op) {},
              ),
        ),
      ),
    );
  }

  group('LandscapeLayoutWidget', () {
    testWidgets('deve renderizar CalculatorDisplayWidget', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(CalculatorDisplayWidget), findsOneWidget);
    });

    testWidgets('deve renderizar o keypad recebido', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(CalculatorKeypadWidget), findsOneWidget);
    });

    testWidgets('deve exibir texto do display', (tester) async {
      await tester.pumpWidget(createTestWidget(displayText: '42'));

      expect(find.text('42'), findsOneWidget);
    });

    testWidgets('deve exibir expressão do display', (tester) async {
      await tester.pumpWidget(
        createTestWidget(displayText: '3', expressionDisplay: '10 +'),
      );

      expect(find.text('10 +'), findsOneWidget);
    });

    testWidgets('deve usar layout Row com display e teclado lado a lado', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      final row = tester.widget<Row>(find.byType(Row).first);
      expect(row.crossAxisAlignment, CrossAxisAlignment.stretch);
    });

    testWidgets('coluna do keypad é rolável (SingleChildScrollView)', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });
}
