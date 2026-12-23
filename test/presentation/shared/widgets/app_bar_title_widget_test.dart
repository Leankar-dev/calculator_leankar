import 'package:calculator_05122025/presentation/shared/widgets/app_bar_title_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

void main() {
  Widget createTestWidget({required String text, required double width}) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: AppBarTitleWidget(text: text),
          ),
        ),
      ),
    );
  }

  group('AppBarTitleWidget', () {
    testWidgets('exibe o texto informado', (tester) async {
      await tester.pumpWidget(
        createTestWidget(text: 'Calculadora IMC', width: 400),
      );
      expect(find.text('Calculadora IMC'), findsOneWidget);
    });

    testWidgets('reduz o texto para caber em largura estreita sem cortar', (
      tester,
    ) async {
      await tester.pumpWidget(
        createTestWidget(text: 'Calculadora Científica', width: 120),
      );
      final titleRect = tester.getRect(find.byType(AppBarTitleWidget));
      final textRect = tester.getRect(find.text('Calculadora Científica'));
      expect(textRect.width, lessThanOrEqualTo(titleRect.width));
      expect(tester.takeException(), isNull);
    });

    testWidgets('mantém o tamanho titleLarge dentro da NeumorphicAppBar', (
      tester,
    ) async {
      await tester.pumpWidget(
        NeumorphicApp(
          home: Scaffold(
            appBar: NeumorphicAppBar(
              title: const AppBarTitleWidget(text: 'IMC'),
            ),
          ),
        ),
      );
      final title = find.text('IMC');
      final expectedStyle = Theme.of(
        tester.element(title),
      ).textTheme.titleLarge;
      final renderedStyle = tester.widget<Text>(title).style;
      expect(expectedStyle?.fontSize, isNotNull);
      expect(renderedStyle?.fontSize, expectedStyle?.fontSize);
      expect(renderedStyle?.letterSpacing, expectedStyle?.letterSpacing);
      expect(renderedStyle?.height, expectedStyle?.height);
    });
  });
}
