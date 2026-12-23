import 'package:calculator_05122025/utils/constants/app_strings.dart';

class CalculationHistory {
  final String expression;
  final String result;
  final DateTime timestamp;

  CalculationHistory({
    required this.expression,
    required this.result,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      AppStrings.historyJsonExpressionKey: expression,
      AppStrings.historyJsonResultKey: result,
      AppStrings.historyJsonTimestampKey: timestamp.toIso8601String(),
    };
  }

  factory CalculationHistory.fromJson(Map<String, dynamic> json) {
    final expression = json[AppStrings.historyJsonExpressionKey];
    final result = json[AppStrings.historyJsonResultKey];
    final timestamp = json[AppStrings.historyJsonTimestampKey];

    if (expression == null || expression is! String) {
      throw FormatException(
        'Campo "${AppStrings.historyJsonExpressionKey}" inválido ou ausente',
      );
    }
    if (result == null || result is! String) {
      throw FormatException(
        'Campo "${AppStrings.historyJsonResultKey}" inválido ou ausente',
      );
    }
    if (timestamp == null || timestamp is! String) {
      throw FormatException(
        'Campo "${AppStrings.historyJsonTimestampKey}" inválido ou ausente',
      );
    }

    DateTime parsedTimestamp;
    try {
      parsedTimestamp = DateTime.parse(timestamp).toUtc();
    } catch (e) {
      throw FormatException('Formato de timestamp inválido: $timestamp');
    }

    return CalculationHistory(
      expression: expression,
      result: result,
      timestamp: parsedTimestamp,
    );
  }
}
