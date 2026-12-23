import 'package:calculator_05122025/domain/gateways/ads_gateway.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/domain/repositories/ad_consent_repository.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_load_status.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_state.dart';
import 'package:flutter/foundation.dart';

const String _adConsentLogTag = 'AdConsentViewModel';

class AdConsentViewModel extends ChangeNotifier {
  AdConsentViewModel({
    required this._repository,
    required this._adsGateway,
    required this._logger,
  });

  final AdConsentRepository _repository;
  final AdsGateway _adsGateway;
  final AppLogger _logger;

  AdConsentState _state = const AdConsentState();

  AdConsentState get state => _state;
  bool get isPlatformSupported => _adsGateway.isSupported;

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

    final savedChoice = await _repository.load();

    if (savedChoice == null) {
      _update(
        _state.copyWith(loadStatus: AdConsentLoadStatus.pendingUserChoice),
      );
      _logger.info(
        'Sem preferência salva: aguardando escolha do usuário',
        tag: _adConsentLogTag,
      );
      return;
    }

    await _applyConsent(savedChoice);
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
      await _adsGateway.applyConsent(accepted: accepted);
    } catch (e) {
      _logger.warning(
        'Falha ao aplicar o consentimento no SDK: $e',
        tag: _adConsentLogTag,
      );
    }

    if (accepted && _state.canRequestAds) {
      await _startAds();
    }

    _logger.info(
      'Consentimento finalizado: canRequestAds=${_state.canRequestAds}, '
      'loadStatus=${_state.loadStatus.name}',
      tag: _adConsentLogTag,
    );
  }

  Future<void> _startAds() async {
    final result = await _adsGateway.initialize();
    if (result.isFailure) {
      _logger.warning(
        'Falha ao inicializar SDK após consentimento: ${result.errorFullMessage}',
        tag: _adConsentLogTag,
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
    final persisted = await _repository.load() ?? false;
    _update(_state.copyWith(canRequestAds: persisted));
  }

  Future<void> _persistConsentStatus({required bool canRequestAds}) async {
    try {
      await _repository.save(canRequestAds: canRequestAds);
    } catch (e) {
      _logger.warning(
        'Falha ao salvar o consentimento: $e',
        tag: _adConsentLogTag,
      );
    }
  }
}
