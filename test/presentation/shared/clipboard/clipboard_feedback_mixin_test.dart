import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/clipboard/clipboard_feedback_mixin.dart';
import 'package:calculator_05122025/presentation/shared/clipboard/paste_result.dart';
import 'package:calculator_05122025/presentation/shared/l10n/paste_result_l10n_extension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/app_dependencies_factory.dart';
import '../../../helpers/l10n_test_app.dart';
import '../../../mocks/mock_clipboard_gateway.dart';

class _ClipboardHost extends StatefulWidget {
  const _ClipboardHost({required this.wasCopied, required this.pasteResult});

  final bool wasCopied;
  final PasteResult pasteResult;

  @override
  State<_ClipboardHost> createState() => _ClipboardHostState();
}

class _ClipboardHostState extends State<_ClipboardHost>
    with ClipboardFeedbackMixin {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: () => copyWithFeedback(() async => widget.wasCopied),
          child: const Text('copiar'),
        ),
        TextButton(
          onPressed: () => pasteWithFeedback(() async => widget.pasteResult),
          child: const Text('colar'),
        ),
      ],
    );
  }
}

void main() {
  Future<AppLocalizations> pumpHost(
    WidgetTester tester, {
    bool wasCopied = true,
    PasteResult pasteResult = PasteResult.success,
    bool hasSystemCopyNotice = false,
  }) async {
    await tester.pumpWidget(
      L10nTestApp(
        dependencies: buildTestDependencies(
          clipboard: MockClipboardGateway()
            ..hasSystemCopyNotice = hasSystemCopyNotice,
        ),
        child: Scaffold(
          body: _ClipboardHost(wasCopied: wasCopied, pasteResult: pasteResult),
        ),
      ),
    );
    return AppLocalizations.of(tester.element(find.byType(_ClipboardHost)));
  }

  testWidgets('cópia concluída mostra o aviso', (tester) async {
    final l10n = await pumpHost(tester);

    await tester.tap(find.text('copiar'));
    await tester.pump();

    expect(find.text(l10n.snackbarValueCopied), findsOneWidget);
  });

  testWidgets('aviso do sistema dispensa o aviso do app', (tester) async {
    await pumpHost(tester, hasSystemCopyNotice: true);

    await tester.tap(find.text('copiar'));
    await tester.pump();

    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('cópia que falha não mostra aviso', (tester) async {
    await pumpHost(tester, wasCopied: false);

    await tester.tap(find.text('copiar'));
    await tester.pump();

    expect(find.byType(SnackBar), findsNothing);
  });

  for (final pasteResult in PasteResult.values) {
    testWidgets('colagem com ${pasteResult.name}', (tester) async {
      final l10n = await pumpHost(tester, pasteResult: pasteResult);
      final message = pasteResult.feedbackMessage(l10n);

      await tester.tap(find.text('colar'));
      await tester.pump();

      if (message == null) {
        expect(find.byType(SnackBar), findsNothing);
      } else {
        expect(find.text(message), findsOneWidget);
      }
    });
  }
}
