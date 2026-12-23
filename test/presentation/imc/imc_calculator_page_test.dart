import 'package:calculator_05122025/presentation/imc/imc_calculator_page.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_calculate_button_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_disclaimer_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_input_field_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_result_card_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/app_back_button_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../../helpers/l10n_test_app.dart';
import '../../helpers/roboto_font_loader.dart';

void main() {
  setUpAll(RobotoFontLoader.load);

  Widget buildTestWidget() {
    return const L10nTestApp(
      child: ImcCalculatorPage(),
    );
  }

  group('ImcCalculatorPage', () {
    testWidgets('deve carregar sem erros com campos e botão visíveis', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      expect(find.byType(ImcInputFieldWidget), findsNWidgets(2));
      expect(find.byType(ImcCalculateButtonWidget), findsOneWidget);
    });

    testWidgets('deve exibir título na AppBar', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      expect(find.text('Calculadora IMC'), findsOneWidget);
    });

    testWidgets('campos em branco + calcular deve exibir mensagem de erro', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      await tester.tap(find.byType(ImcCalculateButtonWidget));
      await tester.pumpAndSettle();

      expect(find.byType(ImcResultCardWidget), findsNothing);
      expect(find.textContaining('inválido'), findsOneWidget);
    });

    testWidgets('deve exibir ImcResultCardWidget com valores válidos', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      final fields = find.byType(TextField);
      await tester.enterText(fields.first, '70');
      await tester.pump();
      await tester.enterText(fields.last, '170');
      await tester.pump();

      await tester.tap(find.byType(ImcCalculateButtonWidget));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(ImcResultCardWidget), findsOneWidget);
      expect(find.text('Peso normal'), findsOneWidget);
    });

    testWidgets('botão reset deve limpar campos e resultado', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      final fields = find.byType(TextField);
      await tester.enterText(fields.first, '70');
      await tester.pump();
      await tester.enterText(fields.last, '170');
      await tester.pump();

      await tester.tap(find.byType(ImcCalculateButtonWidget));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.byType(ImcResultCardWidget), findsOneWidget);

      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(ImcResultCardWidget), findsNothing);
    });

    testWidgets('deve exibir botão de voltar na AppBar', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      expect(find.byIcon(Icons.arrow_back_ios_new), findsOneWidget);
    });

    Future<void> fillAndFocusHeight(WidgetTester tester) async {
      final fields = find.byType(TextField);
      await tester.enterText(fields.first, '70');
      await tester.enterText(fields.last, '170');
      await tester.pump();
    }

    bool hasFocusedField(WidgetTester tester) => tester
        .stateList<EditableTextState>(find.byType(EditableText))
        .any((field) => field.widget.focusNode.hasFocus);

    testWidgets('voltar e recarregar têm a mesma distância das bordas', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final leftGap = tester.getRect(find.byType(AppBackButtonWidget)).left;
      final resetButton = find.ancestor(
        of: find.byIcon(Icons.refresh),
        matching: find.byType(NeumorphicButton),
      );
      final screenWidth = tester.getSize(find.byType(ImcCalculatorPage)).width;
      final rightGap = screenWidth - tester.getRect(resetButton).right;

      expect(rightGap, closeTo(leftGap, 0.5));
    });

    testWidgets('calcular fecha o teclado', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await fillAndFocusHeight(tester);
      expect(hasFocusedField(tester), isTrue);

      await tester.tap(find.byType(ImcCalculateButtonWidget));
      await tester.pumpAndSettle();

      expect(hasFocusedField(tester), isFalse);
      expect(tester.testTextInput.isVisible, isFalse);
    });

    testWidgets('concluir pelo teclado na altura calcula', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await fillAndFocusHeight(tester);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.byType(ImcResultCardWidget), findsOneWidget);
    });

    testWidgets('o aviso de uso aparece só com resultado', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.byType(ImcDisclaimerWidget), findsNothing);

      await fillAndFocusHeight(tester);
      await tester.tap(find.byType(ImcCalculateButtonWidget));
      await tester.pumpAndSettle();

      expect(find.byType(ImcDisclaimerWidget), findsOneWidget);
    });

    testWidgets('o resultado fica visível em tela baixa', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 480);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(buildTestWidget());
      await fillAndFocusHeight(tester);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.text('Peso normal').hitTestable(), findsOneWidget);
    });
  });
}
