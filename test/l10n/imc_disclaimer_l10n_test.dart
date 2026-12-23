import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    test('aviso do IMC e troca de sinal têm texto em $locale', () async {
      final l10n = await AppLocalizations.delegate.load(locale);

      expect(l10n.imcDisclaimer, isNotEmpty);
      expect(l10n.semanticToggleSign, isNotEmpty);
    });
  }

  test('o aviso do IMC é traduzido em cada idioma', () async {
    final disclaimers = <String>{};
    for (final locale in AppLocalizations.supportedLocales) {
      final l10n = await AppLocalizations.delegate.load(locale);
      disclaimers.add(l10n.imcDisclaimer);
    }

    expect(disclaimers, hasLength(5));
  });
}
