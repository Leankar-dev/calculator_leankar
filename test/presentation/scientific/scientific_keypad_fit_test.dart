import 'package:calculator_05122025/presentation/scientific/scientific_calculator_page.dart';
import 'package:calculator_05122025/presentation/shared/widgets/button_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../../helpers/l10n_test_app.dart';
import '../../helpers/roboto_font_loader.dart';
import '../../helpers/text_scaled_box.dart';

void main() {
  const minimumTouchTarget = 48.0;

  setUpAll(RobotoFontLoader.load);

  Future<void> pumpScientific(
    WidgetTester tester,
    Size size, {
    double textScale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      L10nTestApp(
        child: Builder(
          builder: (context) => TextScaledBox(
            textScale: textScale,
            child: const ScientificCalculatorPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder keyWithText(String text) => find.ancestor(
    of: find.text(text),
    matching: find.byType(ButtonWidget),
  );

  testWidgets('teclado inteiro aparece sem rolar em um celular comum', (
    tester,
  ) async {
    const size = Size(411, 840);
    await pumpScientific(tester, size);

    expect(
      tester.getRect(keyWithText('=')).bottom,
      lessThanOrEqualTo(size.height),
    );
  });

  for (final size in const [Size(320, 640), Size(411, 840)]) {
    for (final textScale in const [1.0, 2.0]) {
      testWidgets('teclas mantêm toque mínimo em $size com texto $textScale', (
        tester,
      ) async {
        await pumpScientific(tester, size, textScale: textScale);

        expect(tester.takeException(), isNull);
        expect(
          tester.getSize(keyWithText('7')).height,
          greaterThanOrEqualTo(minimumTouchTarget),
        );
      });
    }
  }

  testWidgets('tela alta mantém o tamanho natural das teclas', (tester) async {
    await pumpScientific(tester, const Size(411, 1400));

    final key = tester.getSize(
      find.descendant(
        of: keyWithText('7'),
        matching: find.byType(NeumorphicButton),
      ),
    );

    expect(key.height, greaterThan(60));
    expect(key.height, lessThan(90));
  });
}
