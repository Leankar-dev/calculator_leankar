import 'package:calculator_05122025/presentation/imc/widgets/imc_input_field_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

void main() {
  late TextEditingController textController;

  setUp(() {
    textController = TextEditingController();
  });

  tearDown(() {
    textController.dispose();
  });

  Widget buildTestWidget({
    void Function(String)? onChanged,
    bool hasError = false,
  }) {
    return NeumorphicApp(
      home: Scaffold(
        body: ImcInputFieldWidget(
          label: 'Peso',
          unit: 'kg',
          hint: '70,0',
          icon: Icons.monitor_weight_outlined,
          hasError: hasError,
          controller: textController,
          onChanged: onChanged ?? (_) {},
          textInputAction: TextInputAction.done,
        ),
      ),
    );
  }

  Color? borderColor(WidgetTester tester) =>
      tester.widget<Neumorphic>(find.byType(Neumorphic)).style?.border.color;

  group('ImcInputFieldWidget', () {
    testWidgets('tocar na unidade foca o campo e mostra a borda', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      expect(borderColor(tester), Colors.transparent);

      await tester.tap(find.text('kg'));
      await tester.pumpAndSettle();

      expect(borderColor(tester), AppColors.imcAccentLight);
    });

    testWidgets('erro muda a cor da borda', (tester) async {
      await tester.pumpWidget(buildTestWidget(hasError: true));

      expect(borderColor(tester), AppColors.errorTextLight);
    });

    testWidgets('deve renderizar o label', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Peso'), findsOneWidget);
    });

    testWidgets('deve renderizar a unidade', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('kg'), findsOneWidget);
    });

    testWidgets('deve renderizar o hint no TextField', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(textField.decoration?.hintText, '70,0');
    });

    testWidgets('deve chamar onChanged ao digitar', (tester) async {
      String captured = '';
      await tester.pumpWidget(buildTestWidget(onChanged: (v) => captured = v));

      await tester.enterText(find.byType(TextField), '75');

      expect(captured, '75');
    });

    testWidgets('deve renderizar TextField com teclado numérico', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final textField = tester.widget<TextField>(find.byType(TextField));
      expect(
        textField.keyboardType,
        const TextInputType.numberWithOptions(decimal: true),
      );
    });

    testWidgets('deve aceitar dígitos, vírgula e ponto', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.enterText(find.byType(TextField), '70,5');
      expect(textController.text, '70,5');

      await tester.enterText(find.byType(TextField), '70.5');
      expect(textController.text, '70.5');
    });

    testWidgets('deve descartar letras e símbolos digitados ou colados', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.enterText(find.byType(TextField), 'NaN');
      expect(textController.text, '');

      await tester.enterText(find.byType(TextField), '7a0e-1');
      expect(textController.text, '701');
    });
  });
}
