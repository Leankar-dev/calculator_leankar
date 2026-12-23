import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final expectedTexts = {
    const Locale('pt', 'BR'): 'Formato ambíguo. Use vírgula para decimais.',
    const Locale('pt'): 'Formato ambíguo. Use vírgula para decimais.',
    const Locale('en'): 'Ambiguous format. Use a comma for decimals.',
    const Locale('es'): 'Formato ambiguo. Use coma para los decimales.',
    const Locale('it'): 'Formato ambiguo. Usare la virgola per i decimali.',
    const Locale('fr'):
        'Format ambigu. Utilisez la virgule pour les décimales.',
  };

  group('snackbarAmbiguousPaste', () {
    for (final entry in expectedTexts.entries) {
      test('está traduzida em ${entry.key.toLanguageTag()}', () async {
        final l10n = await AppLocalizations.delegate.load(entry.key);

        expect(l10n.snackbarAmbiguousPaste, entry.value);
      });
    }
  });
}
