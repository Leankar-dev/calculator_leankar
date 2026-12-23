abstract interface class AdConsentRepository {
  Future<bool?> load();

  Future<void> save({required bool canRequestAds});
}
