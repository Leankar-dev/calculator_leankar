import 'package:calculator_05122025/presentation/calculator/calculator_page.dart';
import 'package:calculator_05122025/presentation/calculator/widgets/app_drawer_widget.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/l10n_test_app.dart';

void main() {
  late List<bool> frameworkHandlesBack;

  setUp(() => frameworkHandlesBack = []);

  Future<void> pumpPageWithOpenDrawer(WidgetTester tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
          frameworkHandlesBack.add(call.arguments as bool);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await tester.pumpWidget(const L10nTestApp(child: CalculatorPage()));
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
  }

  testWidgets('menu aberto avisa o sistema que o app trata o voltar', (
    tester,
  ) async {
    await pumpPageWithOpenDrawer(tester);

    expect(find.byType(AppDrawerWidget), findsOneWidget);
    expect(frameworkHandlesBack.lastOrNull, isTrue);
  });

  testWidgets('voltar fecha o menu e devolve o gesto ao sistema', (
    tester,
  ) async {
    await pumpPageWithOpenDrawer(tester);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(AppDrawerWidget), findsNothing);
    expect(find.byType(CalculatorPage), findsOneWidget);
    expect(frameworkHandlesBack.lastOrNull, isFalse);
  });

  testWidgets('voltar repetido durante o fechamento mantém a calculadora', (
    tester,
  ) async {
    await pumpPageWithOpenDrawer(tester);

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(CalculatorPage), findsOneWidget);
    expect(find.byType(AppDrawerWidget), findsNothing);
  });
}
