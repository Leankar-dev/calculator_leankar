import 'package:calculator_05122025/presentation/shared/widgets/app_back_button_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../../../helpers/l10n_test_app.dart';

void main() {
  testWidgets('volta para a rota anterior e tem nome acessível', (
    tester,
  ) async {
    await tester.pumpWidget(
      const L10nTestApp(child: Scaffold(body: Text('início'))),
    );
    Navigator.of(tester.element(find.text('início'))).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            const Scaffold(body: Center(child: AppBackButtonWidget())),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Voltar'), findsOneWidget);

    await tester.tap(find.byType(AppBackButtonWidget));
    await tester.pumpAndSettle();

    expect(find.text('início'), findsOneWidget);
    expect(find.byType(AppBackButtonWidget), findsNothing);
  });
}
