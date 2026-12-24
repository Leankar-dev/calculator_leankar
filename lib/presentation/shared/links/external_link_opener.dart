import 'package:calculator_05122025/app/app_scope.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

abstract final class ExternalLinkOpener {
  static Future<void> open(BuildContext context, String url) async {
    final links = AppScope.of(context).links;
    final messenger = ScaffoldMessenger.of(context);
    final failureMessage = AppLocalizations.of(context).websiteOpenError;
    final wasOpened = await links.open(url);
    if (wasOpened || !messenger.mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(failureMessage),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
