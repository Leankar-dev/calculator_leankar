import 'package:calculator_05122025/presentation/shared/widgets/privacy_policy_link_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_dependencies_factory.dart';
import '../../../helpers/l10n_test_app.dart';
import '../../../mocks/mock_link_gateway.dart';

void main() {
  const policyUrl = 'https://leankar-dev.github.io/calculator-leankar-privacy/';
  final expectedByLocale = <Locale, (String, String)>{
    const Locale('pt', 'BR'): (
      'Política de privacidade',
      'política-de-privacidade--calculator-leankar',
    ),
    const Locale('en'): (
      'Privacy policy',
      'privacy-policy--calculator-leankar',
    ),
    const Locale('es'): (
      'Política de privacidad',
      'política-de-privacidad--calculator-leankar',
    ),
    const Locale('fr'): (
      'Politique de confidentialité',
      'politique-de-confidentialité--calculator-leankar',
    ),
    const Locale('it'): (
      'Informativa sulla privacy',
      'informativa-sulla-privacy--calculator-leankar',
    ),
  };

  Widget buildTestWidget(MockLinkGateway links, Locale locale) {
    return L10nTestApp(
      locale: locale,
      dependencies: buildTestDependencies(links: links),
      child: const Scaffold(body: Center(child: PrivacyPolicyLinkWidget())),
    );
  }

  for (final MapEntry(key: locale, value: (label, anchor))
      in expectedByLocale.entries) {
    testWidgets('abre a política no idioma $locale', (tester) async {
      final links = MockLinkGateway();
      await tester.pumpWidget(buildTestWidget(links, locale));

      await tester.tap(find.text(label));
      await tester.pumpAndSettle();

      expect(links.openedUrls, ['$policyUrl#$anchor']);
      expect(find.byType(SnackBar), findsNothing);
    });
  }

  testWidgets('avisa quando o link não abre', (tester) async {
    final links = MockLinkGateway()..canOpen = false;
    await tester.pumpWidget(buildTestWidget(links, const Locale('pt', 'BR')));

    await tester.tap(find.byType(PrivacyPolicyLinkWidget));
    await tester.pumpAndSettle();

    expect(find.text('Não foi possível abrir o site'), findsOneWidget);
  });

  testWidgets('é anunciado como link e tem área de toque suficiente', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      buildTestWidget(MockLinkGateway(), const Locale('pt', 'BR')),
    );

    expect(
      tester
          .getSemantics(find.text('Política de privacidade'))
          .flagsCollection
          .isLink,
      isTrue,
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    semantics.dispose();
  });
}
