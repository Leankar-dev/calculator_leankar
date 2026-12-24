import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/domain/gateways/clipboard_gateway.dart';
import 'package:calculator_05122025/domain/gateways/link_gateway.dart';
import 'package:calculator_05122025/domain/repositories/history_repository.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:calculator_05122025/presentation/settings/settings_view_model.dart';

final class AppDependencies {
  final SettingsViewModel settings;
  final AdConsentViewModel adConsent;
  final HistoryRepository calculatorHistory;
  final HistoryRepository scientificHistory;
  final ClipboardGateway clipboard;
  final LinkGateway links;
  final AppLogger logger;

  const AppDependencies({
    required this.settings,
    required this.adConsent,
    required this.calculatorHistory,
    required this.scientificHistory,
    required this.clipboard,
    required this.links,
    required this.logger,
  });
}
