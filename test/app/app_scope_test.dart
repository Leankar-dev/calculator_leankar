import 'package:calculator_05122025/app/app_scope.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_dependencies_factory.dart';

void main() {
  testWidgets('entrega as dependências a quem está abaixo', (tester) async {
    final dependencies = buildTestDependencies();
    late BuildContext descendant;

    await tester.pumpWidget(
      AppScope(
        dependencies: dependencies,
        child: Builder(
          builder: (context) {
            descendant = context;
            return const SizedBox();
          },
        ),
      ),
    );

    expect(AppScope.of(descendant), same(dependencies));
  });

  testWidgets('sem AppScope falha com mensagem clara', (tester) async {
    await tester.pumpWidget(const SizedBox());

    expect(
      () => AppScope.of(tester.element(find.byType(SizedBox))),
      throwsA(
        isA<AssertionError>().having(
          (error) => error.message,
          'message',
          'AppScope ausente na árvore de widgets',
        ),
      ),
    );
  });
}
