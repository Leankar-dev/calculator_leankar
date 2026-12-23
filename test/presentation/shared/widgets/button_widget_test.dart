import 'package:calculator_05122025/presentation/shared/widgets/button_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../../../helpers/l10n_test_app.dart';

void main() {
  Widget createTestWidget({
    required String text,
    required VoidCallback onPressed,
    Color? color,
  }) {
    return L10nTestApp(
      child: Scaffold(
        body: Row(
          children: [
            ButtonWidget(
              text: text,
              onPressed: onPressed,
              color: color,
            ),
          ],
        ),
      ),
    );
  }

  group('ButtonWidget', () {
    testWidgets('deve exibir o texto corretamente', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          text: '5',
          onPressed: () {},
        ),
      );

      expect(find.text('5'), findsOneWidget);
    });

    testWidgets('deve chamar onPressed ao ser pressionado', (tester) async {
      bool wasPressed = false;

      await tester.pumpWidget(
        createTestWidget(
          text: '7',
          onPressed: () => wasPressed = true,
        ),
      );

      await tester.tap(find.text('7'));
      await tester.pumpAndSettle();

      expect(wasPressed, isTrue);
    });

    testWidgets('deve renderizar com cor customizada', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          text: 'C',
          onPressed: () {},
          color: Colors.red,
        ),
      );

      final textWidget = tester.widget<Text>(find.text('C'));
      expect(textWidget.style?.color, Colors.red);
    });

    testWidgets('deve renderizar sem cor customizada', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          text: '1',
          onPressed: () {},
        ),
      );

      final textWidget = tester.widget<Text>(find.text('1'));
      expect(textWidget.style?.color, Colors.black87);
    });

    testWidgets('deve conter NeumorphicButton', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          text: '0',
          onPressed: () {},
        ),
      );

      expect(find.byType(NeumorphicButton), findsOneWidget);
    });

    for (final (locale, expectedLabel) in [
      (const Locale('pt', 'BR'), 'Dividir'),
      (const Locale('en'), 'Divide'),
    ]) {
      testWidgets('leitor de tela anuncia só "$expectedLabel" em $locale', (
        tester,
      ) async {
        await tester.pumpWidget(
          L10nTestApp(
            locale: locale,
            child: Scaffold(
              body: Row(
                children: [ButtonWidget(text: '÷', onPressed: () {})],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester.getSemantics(find.byType(NeumorphicButton)),
          matchesSemantics(
            label: expectedLabel,
            isButton: true,
            hasTapAction: true,
          ),
        );
      });
    }

    testWidgets('rótulo longo fica em uma linha e não muda a altura', (
      tester,
    ) async {
      await tester.pumpWidget(
        L10nTestApp(
          child: Scaffold(
            body: SingleChildScrollView(
              child: SizedBox(
                width: 250,
                child: Row(
                  children: [
                    for (final label in ['DEG', 'SHIFT', '7', '8'])
                      ButtonWidget(text: label, onPressed: () {}),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final buttons = find.byType(NeumorphicButton);
      final heights = [
        for (var index = 0; index < 4; index++)
          tester.getSize(buttons.at(index)).height,
      ];
      expect(heights.toSet(), hasLength(1));
      expect(
        tester.getRect(find.text('SHIFT')).width,
        lessThanOrEqualTo(tester.getRect(buttons.at(1)).width),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('deve estar dentro de um Expanded', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          text: '9',
          onPressed: () {},
        ),
      );

      expect(find.byType(Expanded), findsOneWidget);
    });
  });
}
