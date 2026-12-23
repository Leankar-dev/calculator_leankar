import 'dart:async';

import 'package:calculator_05122025/data/gateways/ad_platform_support.dart';
import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/gateways/ads_gateway.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/domain/result.dart';
import 'package:calculator_05122025/utils/env/app_env.dart';
import 'package:unity_levelplay_mediation/unity_levelplay_mediation.dart';

const String _logTag = 'LevelPlayAdsGateway';

class LevelPlayAdsGateway implements AdsGateway {
  LevelPlayAdsGateway({required this._logger});

  static const Duration _initializationTimeout = Duration(seconds: 15);

  final AppLogger _logger;

  Future<Result<bool>>? _initialization;

  @override
  bool get isSupported => AdPlatformSupport.isSupported;

  @override
  Future<void> applyConsent({required bool accepted}) =>
      LevelPlayPrivacySettings.setGDPRConsent(accepted);

  @override
  Future<Result<bool>> initialize() {
    final pendingInitialization = _initialization;
    if (pendingInitialization != null) {
      return pendingInitialization;
    }

    final initialization = _initializeSdk().then((result) {
      if (result.isFailure) {
        _initialization = null;
      }
      return result;
    });
    _initialization = initialization;
    return initialization;
  }

  Future<Result<bool>> _initializeSdk() async {
    final completer = Completer<Result<bool>>();

    try {
      await LevelPlay.init(
        initRequest: LevelPlayInitRequest.builder(
          AppEnv.unityAppKeyAndroid,
        ).build(),
        initListener: _InitializationListener(completer, _logger),
      );
    } catch (e, stackTrace) {
      _logger.error(
        'Falha na inicialização',
        tag: _logTag,
        error: e,
        stackTrace: stackTrace,
      );
      return Result.failure(ErrorType.adInitError, e.toString());
    }

    return completer.future.timeout(
      _initializationTimeout,
      onTimeout: () {
        _logger.warning(
          'Tempo esgotado aguardando a inicialização do SDK',
          tag: _logTag,
        );
        return Result.failure(
          ErrorType.adInitError,
          'Tempo esgotado aguardando a inicialização',
        );
      },
    );
  }
}

class _InitializationListener implements LevelPlayInitListener {
  _InitializationListener(this._completer, this._logger);

  final Completer<Result<bool>> _completer;
  final AppLogger _logger;

  @override
  void onInitSuccess(LevelPlayConfiguration configuration) {
    _logger.info('SDK inicializado', tag: _logTag);
    if (!_completer.isCompleted) {
      _completer.complete(Result.success(true));
    }
  }

  @override
  void onInitFailed(LevelPlayInitError error) {
    _logger.error(
      'Falha na inicialização',
      tag: _logTag,
      error: error.errorMessage,
    );
    if (!_completer.isCompleted) {
      _completer.complete(
        Result.failure(ErrorType.adInitError, error.errorMessage),
      );
    }
  }
}
