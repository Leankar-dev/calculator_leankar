import 'package:calculator_05122025/presentation/calculator/calculator_page.dart';
import 'package:calculator_05122025/presentation/imc/imc_calculator_page.dart';
import 'package:calculator_05122025/presentation/scientific/scientific_calculator_page.dart';
import 'package:calculator_05122025/presentation/settings/settings_page.dart';
import 'package:calculator_05122025/presentation/shared/widgets/app_bar_title_widget.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n_test_app.dart';

void main() {
  const pages = <Widget>[
    CalculatorPage(),
    ScientificCalculatorPage(),
    ImcCalculatorPage(),
    SettingsPage(),
  ];

  for (final page in pages) {
    testWidgets('título de ${page.runtimeType} fica centralizado', (
      tester,
    ) async {
      await tester.pumpWidget(L10nTestApp(child: page));
      await tester.pumpAndSettle();

      final screenWidth =
          tester.view.physicalSize.width / tester.view.devicePixelRatio;
      expect(
        tester.getCenter(find.byType(AppBarTitleWidget)).dx,
        closeTo(screenWidth / 2, 1),
      );
    });
  }
}
