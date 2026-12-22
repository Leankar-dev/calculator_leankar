import 'package:calculator_05122025/utils/result.dart';
import 'package:unity_levelplay_mediation/unity_levelplay_mediation.dart';

Result<LevelPlayConfiguration> buildLevelPlaySuccess() {
  return Result.success(LevelPlayConfiguration(isAdQualityEnabled: false));
}
