import 'package:calculator_05122025/app/app_scope.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/clipboard/paste_result.dart';
import 'package:calculator_05122025/presentation/shared/l10n/paste_result_l10n_extension.dart';
import 'package:material_ui/material_ui.dart';

mixin ClipboardFeedbackMixin<T extends StatefulWidget> on State<T> {
  static const Duration _snackBarDuration = Duration(seconds: 1);

  Future<void> copyWithFeedback(Future<bool> Function() copy) async {
    final wasCopied = await copy();
    if (!wasCopied || !mounted) return;
    final hasSystemNotice = await AppScope.of(
      context,
    ).clipboard.showsSystemCopyNotice();
    if (hasSystemNotice || !mounted) return;
    _showSnackBar(AppLocalizations.of(context).snackbarValueCopied);
  }

  Future<void> pasteWithFeedback(
    Future<PasteResult> Function() paste,
  ) async {
    final result = await paste();
    if (!mounted) return;
    final message = result.feedbackMessage(AppLocalizations.of(context));
    if (message == null) return;
    _showSnackBar(message);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: _snackBarDuration,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
