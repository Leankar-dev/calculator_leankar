import 'dart:async';

import 'package:calculator_05122025/services/level_play_ad_service.dart';
import 'package:calculator_05122025/utils/enums/error_type.dart';
import 'package:calculator_05122025/utils/result.dart';
import 'package:unity_levelplay_mediation/unity_levelplay_mediation.dart';

class MockLevelPlayAdService extends LevelPlayAdService {
  int initializeCallCount = 0;
  Result<LevelPlayConfiguration>? initializeResult;
  Completer<Result<LevelPlayConfiguration>>? pendingInitialization;

  bool get initializeCalled => initializeCallCount > 0;

  @override
  Future<Result<LevelPlayConfiguration>> initialize() async {
    initializeCallCount++;
    final pending = pendingInitialization;
    if (pending != null) {
      return pending.future;
    }
    return initializeResult ??
        Result.failure(ErrorType.adInitError, 'mock: sem SDK real');
  }
}
