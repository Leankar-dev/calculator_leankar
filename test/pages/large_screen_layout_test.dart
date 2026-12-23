import 'package:calculator_05122025/controllers/settings_controller.dart';
import 'package:calculator_05122025/pages/calculator_page.dart';
import 'package:calculator_05122025/pages/imc_calculator_page.dart';
import 'package:calculator_05122025/pages/scientific_calculator_page.dart';
import 'package:calculator_05122025/pages/settings_page.dart';
import 'package:calculator_05122025/widgets/landscape_layout_widget.dart';
import 'package:calculator_05122025/widgets/portrait_layout_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/l10n_test_app.dart';

void main() {
  const screenSizes = {
    'tablet em retrato': Size(800, 1280),
    'tablet em paisagem': Size(1280, 800),
    'dobrável em retrato': Size(673, 841),
    'dobrável em paisagem': Size(841, 673),
  };
  final pages = <String, Widget>{
    'calculadora': const CalculatorPage(),
    'científica': const ScientificCalculatorPage(),
    'IMC': const ImcCalculatorPage(),
    'configurações': SettingsPage(controller: SettingsController.instance),
  };

  Future<void> pumpPage(WidgetTester tester, Widget page, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(L10nTestApp(child: page));
    await tester.pumpAndSettle();
  }

  group('Telas grandes', () {
    for (final screen in screenSizes.entries) {
      for (final page in pages.entries) {
        testWidgets('${page.key} cabe em ${screen.key}', (tester) async {
          await pumpPage(tester, page.value, screen.value);

          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('a calculadora troca de layout ao girar', (tester) async {
      await pumpPage(tester, const CalculatorPage(), const Size(800, 1280));
      await tester.tap(find.text('7'));
      await tester.pumpAndSettle();
      expect(find.byType(PortraitLayoutWidget), findsOneWidget);

      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();

      expect(find.byType(LandscapeLayoutWidget), findsOneWidget);
      expect(find.text('7'), findsNWidgets(2));
    });
  });
}
