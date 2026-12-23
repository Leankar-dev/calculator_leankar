import 'package:calculator_05122025/controllers/settings_controller.dart';
import 'package:calculator_05122025/pages/calculator_page.dart';
import 'package:calculator_05122025/pages/imc_calculator_page.dart';
import 'package:calculator_05122025/pages/scientific_calculator_page.dart';
import 'package:calculator_05122025/pages/settings_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n_test_app.dart';
import '../helpers/roboto_font_loader.dart';
import '../helpers/text_scaled_box.dart';

void main() {
  const widths = [320.0, 360.0, 411.0, 600.0];
  const height = 800.0;
  const enlargedText = 1.3;
  final pages = <String, Widget>{
    'calculadora': const CalculatorPage(),
    'científica': const ScientificCalculatorPage(),
    'IMC': const ImcCalculatorPage(),
    'configurações': SettingsPage(controller: SettingsController.instance),
  };

  setUpAll(RobotoFontLoader.load);

  for (final width in widths) {
    for (final MapEntry(key: name, value: page) in pages.entries) {
      testWidgets('$name cabe em $width dp com texto ampliado', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, height);
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          L10nTestApp(
            child: Builder(
              builder: (context) =>
                  TextScaledBox(textScale: enlargedText, child: page),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  }
}
