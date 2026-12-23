import 'package:calculator_05122025/presentation/calculator/calculator_page.dart';
import 'package:calculator_05122025/presentation/consent/widgets/ad_consent_dialog_widget.dart';
import 'package:calculator_05122025/presentation/imc/imc_calculator_page.dart';
import 'package:calculator_05122025/presentation/scientific/scientific_calculator_page.dart';
import 'package:calculator_05122025/presentation/settings/settings_page.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/widgets/landscape_layout_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/portrait_layout_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../helpers/app_dependencies_factory.dart';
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
    'configurações': const SettingsPage(),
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

    for (final pageName in ['IMC', 'configurações']) {
      testWidgets('$pageName limita e centraliza o conteúdo no tablet', (
        tester,
      ) async {
        const screen = Size(1280, 800);
        await pumpPage(tester, pages[pageName]!, screen);

        final cards = find.descendant(
          of: find.byType(SingleChildScrollView),
          matching: find.byType(Neumorphic),
        );
        for (var index = 0; index < cards.evaluate().length; index++) {
          final width = tester.getSize(cards.at(index)).width;
          expect(width, lessThanOrEqualTo(AppSizes.maxCalculatorWidth));
        }
        final content = find
            .descendant(
              of: find.byType(SingleChildScrollView),
              matching: find.byType(Column),
            )
            .first;
        expect(tester.getCenter(content).dx, closeTo(screen.width / 2, 0.5));
      });
    }

    testWidgets('o diálogo de consentimento não ocupa toda a largura', (
      tester,
    ) async {
      await pumpPage(
        tester,
        AdConsentDialogWidget(viewModel: buildTestDependencies().adConsent),
        const Size(1280, 800),
      );

      final dialog = find.descendant(
        of: find.byType(AdConsentDialogWidget),
        matching: find.byType(Neumorphic),
      );
      expect(
        tester.getSize(dialog.first).width,
        lessThanOrEqualTo(AppSizes.maxCalculatorWidth),
      );
    });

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
