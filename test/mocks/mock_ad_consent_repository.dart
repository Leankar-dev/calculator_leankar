import 'package:calculator_05122025/domain/repositories/ad_consent_repository.dart';

class MockAdConsentRepository implements AdConsentRepository {
  MockAdConsentRepository({this.savedChoice});

  bool? savedChoice;
  bool shouldFailSaving = false;

  @override
  Future<bool?> load() async => savedChoice;

  @override
  Future<void> save({required bool canRequestAds}) async {
    if (shouldFailSaving) throw StateError('armazenamento indisponível');
    savedChoice = canRequestAds;
  }
}
