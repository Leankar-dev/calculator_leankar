import 'package:calculator_05122025/app/app_calculator.dart';
import 'package:calculator_05122025/app/app_dependencies.dart';
import 'package:calculator_05122025/presentation/calculator/calculator_page.dart';
import 'package:calculator_05122025/presentation/splash/app_splash_timeline.dart';
import 'package:calculator_05122025/presentation/splash/splash_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app_dependencies_factory.dart';
import '../mocks/mock_ad_consent_repository.dart';

void main() {
  const beforeStart = Duration(milliseconds: 200);

  late AppDependencies dependencies;

  setUp(() {
    dependencies = buildTestDependencies(
      adConsentRepository: MockAdConsentRepository(savedChoice: false),
    );
  });

  Future<void> pumpThroughSplash(WidgetTester tester) async {
    await tester.pump(beforeStart);
    await tester.pump(AppSplashTimeline.totalDuration);
    await tester.pumpAndSettle();
  }

  group('AppCalculator', () {
    testWidgets('abre a SplashPage como tela inicial', (tester) async {
      await tester.pumpWidget(AppCalculator(dependencies: dependencies));

      expect(find.byType(SplashPage), findsOneWidget);
      expect(find.byType(CalculatorPage), findsNothing);

      await pumpThroughSplash(tester);
    });

    testWidgets('depois da splash exibe a CalculatorPage', (tester) async {
      await tester.pumpWidget(AppCalculator(dependencies: dependencies));

      await pumpThroughSplash(tester);

      expect(find.byType(CalculatorPage), findsOneWidget);
      expect(find.byType(SplashPage), findsNothing);
    });

    for (final (themeMode, iconBrightness) in const [
      (ThemeMode.light, Brightness.dark),
      (ThemeMode.dark, Brightness.light),
    ]) {
      testWidgets('ícones da barra de status contrastam com $themeMode', (
        tester,
      ) async {
        await dependencies.settings.setThemeMode(themeMode);
        await tester.pumpWidget(AppCalculator(dependencies: dependencies));
        await tester.pump(beforeStart);
        expect(
          SystemChrome.latestStyle?.statusBarIconBrightness,
          Brightness.dark,
        );

        await pumpThroughSplash(tester);

        expect(
          SystemChrome.latestStyle?.statusBarIconBrightness,
          iconBrightness,
        );
      });
    }

    testWidgets('chama onSplashReady uma única vez', (tester) async {
      var calls = 0;

      await tester.pumpWidget(
        AppCalculator(dependencies: dependencies, onSplashReady: () => calls++),
      );
      expect(calls, 1);

      await pumpThroughSplash(tester);

      expect(calls, 1);
    });

    testWidgets('funciona sem onSplashReady', (tester) async {
      await tester.pumpWidget(AppCalculator(dependencies: dependencies));

      await pumpThroughSplash(tester);

      expect(tester.takeException(), isNull);
    });

    testWidgets('mudar o tema depois da splash não traz a splash de volta', (
      tester,
    ) async {
      await tester.pumpWidget(AppCalculator(dependencies: dependencies));
      await pumpThroughSplash(tester);

      await dependencies.settings.setThemeMode(ThemeMode.dark);
      await tester.pumpAndSettle();

      expect(find.byType(SplashPage), findsNothing);
      expect(find.byType(CalculatorPage), findsOneWidget);
    });

    testWidgets('mudar o tema durante a splash não reinicia a animação', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        AppCalculator(dependencies: dependencies, onSplashReady: () => calls++),
      );
      await tester.pump(beforeStart);

      await dependencies.settings.setThemeMode(ThemeMode.dark);
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SplashPage), findsOneWidget);
      expect(calls, 1);

      await pumpThroughSplash(tester);
      expect(find.byType(CalculatorPage), findsOneWidget);
    });
  });
}
