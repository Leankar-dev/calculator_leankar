import 'package:calculator_05122025/data/repositories/shared_preferences_ad_consent_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const repository = SharedPreferencesAdConsentRepository();

  test('sem escolha salva devolve null', () async {
    SharedPreferences.setMockInitialValues({});

    expect(await repository.load(), isNull);
  });

  test('lê e grava na chave das versões publicadas', () async {
    SharedPreferences.setMockInitialValues({'ad_consent_can_request': true});
    expect(await repository.load(), isTrue);

    await repository.save(canRequestAds: false);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('ad_consent_can_request'), isFalse);
    expect(await repository.load(), isFalse);
  });
}
