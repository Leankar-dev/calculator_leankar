import 'package:calculator_05122025/domain/gateways/link_gateway.dart';
import 'package:calculator_05122025/presentation/calculator/widgets/app_drawer_widget.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../../../helpers/app_dependencies_factory.dart';
import '../../../helpers/l10n_test_app.dart';
import '../../../mocks/mock_link_gateway.dart';

class _WideDrawerTheme extends StatelessWidget {
  final Widget child;
  const _WideDrawerTheme({required this.child});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        drawerTheme: const DrawerThemeData(width: 600),
      ),
      child: child,
    );
  }
}

void main() {
  Widget createTestWidget({
    VoidCallback? onHistoryTap,
    VoidCallback? onImcTap,
    VoidCallback? onScientificTap,
    VoidCallback? onSettingsTap,
    LinkGateway? links,
  }) {
    return L10nTestApp(
      dependencies: buildTestDependencies(links: links),
      child: _WideDrawerTheme(
        child: Scaffold(
          endDrawer: AppDrawerWidget(
            onHistoryTap: onHistoryTap ?? () {},
            onImcTap: onImcTap ?? () {},
            onScientificTap: onScientificTap ?? () {},
            onSettingsTap: onSettingsTap ?? () {},
          ),
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () => Scaffold.of(ctx).openEndDrawer(),
              child: const Text('abrir drawer'),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> openDrawer(WidgetTester tester) async {
    await tester.tap(find.text('abrir drawer'));
    await tester.pumpAndSettle();
  }

  group('AppDrawerWidget', () {
    testWidgets('deve exibir nome do app no cabeçalho', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      expect(find.text(AppStrings.appName), findsOneWidget);
    });

    testWidgets('deve exibir item Histórico', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      expect(find.text('Histórico'), findsOneWidget);
    });

    testWidgets('deve exibir item Calculadora IMC', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      expect(find.text('Calculadora IMC'), findsOneWidget);
    });

    testWidgets('deve exibir item Calculadora Científica', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      expect(find.text('Calculadora Científica'), findsOneWidget);
    });

    testWidgets('deve exibir item Configurações', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      expect(find.text('Configurações'), findsOneWidget);
    });

    testWidgets('deve exibir ícone de histórico', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      expect(find.byIcon(Icons.history), findsOneWidget);
    });

    testWidgets('deve exibir ícone de IMC', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      expect(find.byIcon(Icons.monitor_weight_outlined), findsOneWidget);
    });

    testWidgets('deve exibir ícone de calculadora científica', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      expect(find.byIcon(Icons.functions), findsOneWidget);
    });

    testWidgets('deve exibir ícone de configurações', (tester) async {
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      expect(find.byIcon(Icons.settings_outlined), findsOneWidget);
    });

    testWidgets('deve exibir quatro NeumorphicButton para os itens do menu', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      expect(find.byType(NeumorphicButton), findsNWidgets(4));
    });

    testWidgets('deve chamar onHistoryTap ao pressionar Histórico', (
      tester,
    ) async {
      bool called = false;

      await tester.pumpWidget(
        createTestWidget(onHistoryTap: () => called = true),
      );
      await openDrawer(tester);

      await tester.tap(find.text('Histórico'));
      await tester.pumpAndSettle();

      expect(called, isTrue);
    });

    testWidgets('deve chamar onImcTap ao pressionar Calculadora IMC', (
      tester,
    ) async {
      bool called = false;

      await tester.pumpWidget(
        createTestWidget(onImcTap: () => called = true),
      );
      await openDrawer(tester);

      await tester.tap(find.text('Calculadora IMC'));
      await tester.pumpAndSettle();

      expect(called, isTrue);
    });

    testWidgets(
      'deve chamar onScientificTap ao pressionar Calculadora Científica',
      (tester) async {
        bool called = false;

        await tester.pumpWidget(
          createTestWidget(onScientificTap: () => called = true),
        );
        await openDrawer(tester);

        await tester.tap(find.text('Calculadora Científica'));
        await tester.pumpAndSettle();

        expect(called, isTrue);
      },
    );

    testWidgets('deve chamar onSettingsTap ao pressionar Configurações', (
      tester,
    ) async {
      bool called = false;

      await tester.pumpWidget(
        createTestWidget(onSettingsTap: () => called = true),
      );
      await openDrawer(tester);

      await tester.tap(find.text('Configurações'));
      await tester.pumpAndSettle();

      expect(called, isTrue);
    });

    testWidgets('exibe a marca do desenvolvedor e o site no rodapé', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      final logo = find.bySemanticsLabel(AppStrings.settingsDeveloperName);
      final website = find.text(AppStrings.settingsWebsiteUrl);
      expect(logo, findsOneWidget);
      expect(website, findsOneWidget);
      expect(
        tester.getTopLeft(logo).dy,
        greaterThan(tester.getBottomLeft(find.text('Configurações')).dy),
      );
      expect(
        tester.getBottomLeft(website).dy,
        greaterThan(tester.getBottomLeft(logo).dy),
      );
    });

    for (final canOpen in [true, false]) {
      testWidgets('tocar no site abre o link e só avisa se falhar: $canOpen', (
        tester,
      ) async {
        final links = MockLinkGateway()..canOpen = canOpen;
        await tester.pumpWidget(createTestWidget(links: links));
        await openDrawer(tester);

        final website = find.text(AppStrings.settingsWebsiteUrl);
        await tester.ensureVisible(website);
        await tester.pumpAndSettle();
        await tester.tap(website);
        await tester.pumpAndSettle();

        expect(links.openedUrls, [AppStrings.settingsWebsiteUrl]);
        expect(find.byType(AppDrawerWidget), findsNothing);
        expect(
          find.text('Não foi possível abrir o site'),
          canOpen ? findsNothing : findsOneWidget,
        );
      });
    }

    testWidgets('o rodapé fica no fim do menu em tela alta', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 1400);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(createTestWidget());
      await openDrawer(tester);

      final website = find.text(AppStrings.settingsWebsiteUrl);
      expect(tester.getBottomLeft(website).dy, greaterThan(1300));
    });
  });
}
