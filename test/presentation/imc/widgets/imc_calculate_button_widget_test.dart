import 'package:calculator_05122025/presentation/imc/widgets/imc_calculate_button_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../../../helpers/contrast_ratio.dart';
import '../../../helpers/l10n_test_app.dart';

void main() {
  Widget buildTestWidget({required VoidCallback onPressed}) {
    return L10nTestApp(
      child: Scaffold(
        body: Center(
          child: ImcCalculateButtonWidget(onPressed: onPressed),
        ),
      ),
    );
  }

  group('ImcCalculateButtonWidget', () {
    testWidgets('deve renderizar o texto do botão', (tester) async {
      await tester.pumpWidget(buildTestWidget(onPressed: () {}));

      expect(find.text('Calcular IMC'), findsOneWidget);
    });

    test('texto tem contraste legível sobre o botão', () {
      expect(
        contrastRatio(AppColors.imcButtonLabel, AppColors.imcButton),
        greaterThanOrEqualTo(4.5),
      );
    });

    testWidgets('usa a cor legível no fundo', (tester) async {
      await tester.pumpWidget(buildTestWidget(onPressed: () {}));

      final button = tester.widget<NeumorphicButton>(
        find.byType(NeumorphicButton),
      );
      expect(button.style?.color, AppColors.imcButton);
    });

    testWidgets('deve chamar onPressed ao ser tocado', (tester) async {
      bool pressed = false;
      await tester.pumpWidget(
        buildTestWidget(onPressed: () => pressed = true),
      );

      await tester.tap(find.text('Calcular IMC'));
      await tester.pumpAndSettle();

      expect(pressed, isTrue);
    });
  });
}
