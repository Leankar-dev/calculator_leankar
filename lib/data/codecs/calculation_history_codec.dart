import 'dart:convert';

import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/domain/result.dart';

final class CalculationHistoryCodec {
  const CalculationHistoryCodec({required this._logger});

  static const String _logTag = 'CalculationHistoryCodec';

  final AppLogger _logger;

  String encode(List<CalculationHistory> history) =>
      jsonEncode(history.map((entry) => entry.toJson()).toList());

  Result<List<CalculationHistory>> decode(String jsonString) {
    if (jsonString.isEmpty) return Result.success(const []);

    final Object? decoded;
    try {
      decoded = jsonDecode(jsonString);
    } on FormatException catch (e) {
      return _corrupted('JSON malformado: ${e.message}');
    }

    if (decoded is! List<Object?>) {
      return _corrupted(
        'Formato inválido: esperado lista, recebido ${decoded.runtimeType}',
      );
    }

    final history = decoded
        .map(_tryParse)
        .whereType<CalculationHistory>()
        .toList();
    _warnAboutSkippedItems(decoded.length - history.length);
    return Result.success(history);
  }

  Result<List<CalculationHistory>> _corrupted(String details) {
    _logger.logError(
      ErrorType.corruptedData,
      tag: _logTag,
      details: details,
    );
    return Result.failure(ErrorType.corruptedData, details);
  }

  CalculationHistory? _tryParse(Object? item) {
    if (item is! Map<String, Object?>) return null;
    try {
      return CalculationHistory.fromJson(item);
    } on FormatException {
      return null;
    }
  }

  void _warnAboutSkippedItems(int skippedCount) {
    if (skippedCount == 0) return;
    _logger.warning(
      'Carregamento parcial: $skippedCount itens inválidos ignorados',
      tag: _logTag,
    );
  }
}
