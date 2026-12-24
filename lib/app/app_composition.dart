import 'package:calculator_05122025/app/app_dependencies.dart';
import 'package:calculator_05122025/data/gateways/flutter_clipboard_gateway.dart';
import 'package:calculator_05122025/data/gateways/level_play_ads_gateway.dart';
import 'package:calculator_05122025/data/gateways/url_launcher_link_gateway.dart';
import 'package:calculator_05122025/data/logging/logger_service.dart';
import 'package:calculator_05122025/data/repositories/shared_preferences_ad_consent_repository.dart';
import 'package:calculator_05122025/data/repositories/shared_preferences_history_repository.dart';
import 'package:calculator_05122025/data/repositories/shared_preferences_settings_repository.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:calculator_05122025/presentation/settings/settings_view_model.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';

abstract final class AppComposition {
  static AppDependencies create() {
    final logger = LoggerService();
    return AppDependencies(
      settings: SettingsViewModel(
        repository: const SharedPreferencesSettingsRepository(),
      ),
      adConsent: AdConsentViewModel(
        repository: const SharedPreferencesAdConsentRepository(),
        adsGateway: LevelPlayAdsGateway(logger: logger),
        logger: logger,
      ),
      calculatorHistory: SharedPreferencesHistoryRepository(
        key: AppStrings.prefHistoryKey,
        logger: logger,
      ),
      scientificHistory: SharedPreferencesHistoryRepository(
        key: AppStrings.prefScientificHistoryKey,
        logger: logger,
      ),
      clipboard: const FlutterClipboardGateway(),
      links: UrlLauncherLinkGateway(logger: logger),
      logger: logger,
    );
  }
}
