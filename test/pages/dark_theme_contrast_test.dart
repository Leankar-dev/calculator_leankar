import 'package:calculator_05122025/controllers/calculator_controller.dart';
import 'package:calculator_05122025/controllers/settings_controller.dart';
import 'package:calculator_05122025/pages/calculator_page.dart';
import 'package:calculator_05122025/pages/imc_calculator_page.dart';
import 'package:calculator_05122025/pages/scientific_calculator_page.dart';
import 'package:calculator_05122025/pages/settings_page.dart';
import 'package:calculator_05122025/utils/constants/app_colors.dart';
import 'package:calculator_05122025/utils/enums/operations_type.dart';
import 'package:calculator_05122025/widgets/calculator_display_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../helpers/contrast_ratio.dart';
import '../helpers/l10n_test_app.dart';
import '../mocks/mock_logger_service.dart';
import '../mocks/mock_storage_service.dart';

void main() {
  const minimumTextContrast = 4.5;

  Color renderedColor(WidgetTester tester, Finder text) => tester
      .widget<RichText>(
        find.descendant(of: text, matching: find.byType(RichText)),
      )
      .text
      .style!
      .color!;

  Future<void> pumpDark(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(
      L10nTestApp(themeMode: ThemeMode.dark, child: page),
    );
    await tester.pumpAndSettle();
  }

  void expectReadable(WidgetTester tester, Finder text, [Color? background]) {
    expect(
      contrastRatio(
        renderedColor(tester, text),
        background ?? AppColors.themeBaseDark,
      ),
      greaterThanOrEqualTo(minimumTextContrast),
      reason: '$text',
    );
  }

  group('texto legível no tema escuro', () {
    testWidgets('teclas, visor e expressão da calculadora', (tester) async {
      final controller = CalculatorController(
        storageService: MockStorageService(),
        logger: MockLoggerService(),
      );
      addTearDown(controller.dispose);
      controller.appendNumber('9');
      controller.setOperationType(OperationsType.addition);
      await pumpDark(tester, CalculatorPage(controller: controller));

      final display = find.byType(CalculatorDisplayWidget);
      final displayBackground = Color.alphaBlend(
        AppColors.operationButton.withValues(alpha: AppColors.colorAlpha),
        AppColors.themeBaseDark,
      );
      expectReadable(tester, find.text('7'));
      expectReadable(
        tester,
        find.descendant(of: display, matching: find.text('9')),
        displayBackground,
      );
      expectReadable(tester, find.text('9 +'), displayBackground);
    });

    final pages = <String, (Widget, List<String>)>{
      'científica': (
        const ScientificCalculatorPage(),
        ['Calculadora Científica', '7', 'SHIFT'],
      ),
      'IMC': (const ImcCalculatorPage(), ['Calculadora IMC', 'kg', 'cm']),
      'configurações': (
        SettingsPage(controller: SettingsController.instance),
        ['Configurações', 'SOBRE O APP', 'E-mail', 'Leankar.dev'],
      ),
    };
    for (final MapEntry(key: name, value: (page, texts)) in pages.entries) {
      testWidgets(name, (tester) async {
        await pumpDark(tester, page);

        for (final text in texts) {
          expectReadable(tester, find.text(text));
        }
      });
    }
  });
}
