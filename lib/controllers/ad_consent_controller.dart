import 'package:calculator_05122025/controllers/ad_consent_state.dart';
import 'package:calculator_05122025/services/level_play_ad_service.dart';
import 'package:calculator_05122025/services/logger_service.dart';
import 'package:calculator_05122025/utils/ad_platform_support.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:calculator_05122025/utils/enums/ad_consent_load_status.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unity_levelplay_mediation/unity_levelplay_mediation.dart';

const String _adConsentControllerLogTag = 'AdConsentController';

class AdConsentController extends ChangeNotifier {
  static final AdConsentController instance = AdConsentController();

  AdConsentController({
    LevelPlayAdService? levelPlayAdService,
    LoggerService? loggerService,
    bool? isPlatformSupported,
  }) : _levelPlayAdService = levelPlayAdService ?? LevelPlayAdService.instance,
       _logger = loggerService ?? LoggerService.instance,
       isPlatformSupported =
           isPlatformSupported ?? AdPlatformSupport.isSupported;

  final LevelPlayAdService _levelPlayAdService;
  final LoggerService _logger;
  final bool isPlatformSupported;

  AdConsentState _state = const AdConsentState();

  AdConsentState get state => _state;

  void _update(AdConsentState newState) {
    _state = newState;
    notifyListeners();
  }

  Future<void> initialize() async {
    if (!isPlatformSupported) {
      _update(_state.copyWith(loadStatus: AdConsentLoadStatus.ready));
      return;
    }

    _update(_state.copyWith(loadStatus: AdConsentLoadStatus.loading));

    final prefs = await SharedPreferences.getInstance();

    if (!prefs.containsKey(AppStrings.prefAdConsentKey)) {
      _update(
        _state.copyWith(loadStatus: AdConsentLoadStatus.pendingUserChoice),
      );
      _logger.info(
        'Sem preferência salva: aguardando escolha do usuário',
        tag: _adConsentControllerLogTag,
      );
      return;
    }

    await _applyConsent(prefs.getBool(AppStrings.prefAdConsentKey) ?? false);
  }

  Future<void> submitUserChoice(bool accepted) async {
    if (!isPlatformSupported || (accepted && _isStartingAds)) return;

    await Future.wait([
      _persistConsentStatus(canRequestAds: accepted),
      _applyConsent(accepted),
    ]);
  }

  Future<void> retryInitialization() async {
    if (_state.loadStatus != AdConsentLoadStatus.failed) return;
    await _applyConsent(_state.canRequestAds);
  }

  bool get _isStartingAds =>
      _state.canRequestAds && _state.loadStatus == AdConsentLoadStatus.loading;

  Future<void> _applyConsent(bool accepted) async {
    _update(
      _state.copyWith(
        canRequestAds: accepted,
        loadStatus: accepted
            ? AdConsentLoadStatus.loading
            : AdConsentLoadStatus.ready,
      ),
    );

    try {
      await LevelPlayPrivacySettings.setGDPRConsent(accepted);
    } catch (e) {
      _logger.warning(
        'Falha ao aplicar LevelPlayPrivacySettings: $e',
        tag: _adConsentControllerLogTag,
      );
    }

    if (accepted && _state.canRequestAds) {
      await _startAds();
    }

    _logger.info(
      'Consentimento finalizado: canRequestAds=${_state.canRequestAds}, '
      'loadStatus=${_state.loadStatus.name}',
      tag: _adConsentControllerLogTag,
    );
  }

  Future<void> _startAds() async {
    final result = await _levelPlayAdService.initialize();
    if (result.isFailure) {
      _logger.warning(
        'Falha ao inicializar SDK após consentimento: ${result.errorFullMessage}',
        tag: _adConsentControllerLogTag,
      );
    }
    if (!_state.canRequestAds) return;

    _update(
      _state.copyWith(
        loadStatus: result.isFailure
            ? AdConsentLoadStatus.failed
            : AdConsentLoadStatus.ready,
      ),
    );
  }

  Future<void> loadPersistedConsent() async {
    final prefs = await SharedPreferences.getInstance();
    final persisted = prefs.getBool(AppStrings.prefAdConsentKey) ?? false;
    _update(_state.copyWith(canRequestAds: persisted));
  }

  Future<void> _persistConsentStatus({required bool canRequestAds}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(AppStrings.prefAdConsentKey, canRequestAds);
    } catch (e) {
      _logger.warning(
        'Falha ao salvar o consentimento: $e',
        tag: _adConsentControllerLogTag,
      );
    }
  }
}
