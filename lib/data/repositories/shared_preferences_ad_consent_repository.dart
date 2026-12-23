import 'package:calculator_05122025/domain/repositories/ad_consent_repository.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class SharedPreferencesAdConsentRepository
    implements AdConsentRepository {
  const SharedPreferencesAdConsentRepository();

  @override
  Future<bool?> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(AppStrings.prefAdConsentKey);
  }

  @override
  Future<void> save({required bool canRequestAds}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppStrings.prefAdConsentKey, canRequestAds);
  }
}
