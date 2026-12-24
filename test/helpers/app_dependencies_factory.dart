import 'package:calculator_05122025/app/app_dependencies.dart';
import 'package:calculator_05122025/domain/gateways/ads_gateway.dart';
import 'package:calculator_05122025/domain/gateways/clipboard_gateway.dart';
import 'package:calculator_05122025/domain/gateways/link_gateway.dart';
import 'package:calculator_05122025/domain/repositories/ad_consent_repository.dart';
import 'package:calculator_05122025/domain/repositories/settings_repository.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:calculator_05122025/presentation/settings/settings_view_model.dart';

import '../mocks/mock_ad_consent_repository.dart';
import '../mocks/mock_ads_gateway.dart';
import '../mocks/mock_app_logger.dart';
import '../mocks/mock_clipboard_gateway.dart';
import '../mocks/mock_history_repository.dart';
import '../mocks/mock_link_gateway.dart';
import '../mocks/mock_settings_repository.dart';

AppDependencies buildTestDependencies({
  SettingsRepository? settingsRepository,
  AdConsentRepository? adConsentRepository,
  AdsGateway? adsGateway,
  ClipboardGateway? clipboard,
  LinkGateway? links,
}) {
  final logger = MockAppLogger();
  return AppDependencies(
    settings: SettingsViewModel(
      repository: settingsRepository ?? MockSettingsRepository(),
    ),
    adConsent: AdConsentViewModel(
      repository: adConsentRepository ?? MockAdConsentRepository(),
      adsGateway: adsGateway ?? MockAdsGateway(isSupported: false),
      logger: logger,
    ),
    calculatorHistory: MockHistoryRepository(),
    scientificHistory: MockHistoryRepository(),
    clipboard: clipboard ?? MockClipboardGateway(),
    links: links ?? MockLinkGateway(),
    logger: logger,
  );
}
