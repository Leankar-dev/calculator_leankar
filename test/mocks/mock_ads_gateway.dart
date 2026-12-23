import 'dart:async';

import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/gateways/ads_gateway.dart';
import 'package:calculator_05122025/domain/result.dart';

class MockAdsGateway implements AdsGateway {
  MockAdsGateway({this.isSupported = true});

  @override
  final bool isSupported;

  final List<bool> appliedConsents = [];
  int initializeCallCount = 0;
  bool shouldFailApplyingConsent = false;
  Result<bool> initializeResult = Result.failure(
    ErrorType.adInitError,
    'mock: sem SDK real',
  );
  Completer<Result<bool>>? pendingInitialization;

  bool get initializeCalled => initializeCallCount > 0;

  @override
  Future<void> applyConsent({required bool accepted}) async {
    if (shouldFailApplyingConsent) throw StateError('SDK indisponível');
    appliedConsents.add(accepted);
  }

  @override
  Future<Result<bool>> initialize() async {
    initializeCallCount++;
    return pendingInitialization?.future ?? initializeResult;
  }
}
