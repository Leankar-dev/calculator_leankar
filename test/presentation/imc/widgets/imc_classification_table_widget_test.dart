import 'dart:ui' show Tristate;

import 'package:calculator_05122025/domain/enums/imc_classification.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_classification_table_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/l10n_test_app.dart';

void main() {
  Widget buildTestWidget({ImcClassification? current}) {
    return L10nTestApp(
      child: Scaffold(
        body: SingleChildScrollView(
          child: ImcClassificationTableWidget(current: current),
        ),
      ),
    );
  }

  testWidgets('lista todas as faixas com seus limites', (tester) async {
    await tester.pumpWidget(buildTestWidget());

    expect(find.text('CLASSIFICAÇÃO DA OMS'), findsOneWidget);
    for (final text in ['Abaixo do peso', 'Obesidade Grau III', '≥ 40,0']) {
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('só a faixa atual é anunciada como selecionada', (tester) async {
    await tester.pumpWidget(
      buildTestWidget(current: ImcClassification.overweight),
    );

    Tristate selectionOf(String label) => tester
        .getSemantics(find.bySemanticsLabel(RegExp('^$label')))
        .flagsCollection
        .isSelected;
    expect(selectionOf('Sobrepeso'), Tristate.isTrue);
    expect(selectionOf('Peso normal'), Tristate.isFalse);
  });
}
