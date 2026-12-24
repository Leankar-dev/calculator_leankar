import 'dart:ui' show Tristate;

import 'package:calculator_05122025/presentation/calculator/calculator_page.dart';
import 'package:calculator_05122025/presentation/imc/imc_calculator_page.dart';
import 'package:calculator_05122025/presentation/scientific/scientific_calculator_page.dart';
import 'package:calculator_05122025/presentation/settings/settings_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/l10n_test_app.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(L10nTestApp(child: page));
    await tester.pumpAndSettle();
  }

  final buttonTooltips = <String, (Widget, String)>{
    'menu da calculadora': (const CalculatorPage(), 'Abrir menu de navegação'),
    'histórico da científica': (const ScientificCalculatorPage(), 'Histórico'),
    'limpar do IMC': (const ImcCalculatorPage(), 'Limpar campos'),
  };
  for (final MapEntry(key: name, value: (page, tooltip))
      in buttonTooltips.entries) {
    testWidgets('botão $name tem nome', (tester) async {
      await pumpPage(tester, page);

      expect(find.byTooltip(tooltip), findsOneWidget);
    });
  }

  for (final fieldLabel in ['Peso (kg)', 'Altura (cm)']) {
    testWidgets('campo $fieldLabel tem nome', (tester) async {
      await pumpPage(tester, const ImcCalculatorPage());

      final field = tester.getSemantics(
        find.bySemanticsLabel(RegExp('^${RegExp.escape(fieldLabel)}')),
      );

      expect(field.flagsCollection.isTextField, isTrue);
    });
  }

  testWidgets('idioma em uso é anunciado como selecionado', (tester) async {
    await pumpPage(tester, const SettingsPage());

    final current = tester.getSemantics(find.bySemanticsLabel('Português'));
    final other = tester.getSemantics(find.bySemanticsLabel('English'));

    expect(current.flagsCollection.isSelected, Tristate.isTrue);
    expect(other.flagsCollection.isSelected, Tristate.isFalse);
    expect(current.flagsCollection.isButton, isTrue);
  });

  for (final page in const [CalculatorPage(), ScientificCalculatorPage()]) {
    testWidgets('visor de ${page.runtimeType} tem nome, valor e área própria', (
      tester,
    ) async {
      await pumpPage(tester, page);

      final display = tester.getSemantics(find.bySemanticsLabel('Visor'));

      expect(display.value, '0');
      expect(display.rect.height, lessThan(300));
    });
  }
}
