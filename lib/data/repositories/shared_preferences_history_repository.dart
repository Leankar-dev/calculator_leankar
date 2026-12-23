import 'package:calculator_05122025/data/codecs/calculation_history_codec.dart';
import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/domain/repositories/history_repository.dart';
import 'package:calculator_05122025/domain/result.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesHistoryRepository implements HistoryRepository {
  SharedPreferencesHistoryRepository({
    required this._key,
    required this._logger,
  }) : _codec = CalculationHistoryCodec(logger: _logger);

  static const String _logTag = 'HistoryRepository';

  final String _key;
  final AppLogger _logger;
  final CalculationHistoryCodec _codec;

  @override
  Future<Result<bool>> save(List<CalculationHistory> history) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = _codec.encode(history);
      final success = await prefs.setString(_key, jsonString);

      if (success) {
        _logger.logStorage(
          'Histórico salvo',
          details: '${history.length} itens',
        );
        return Result.success(true);
      } else {
        _logger.logStorage('Salvar histórico', success: false);
        return Result.failure(ErrorType.historySaveError);
      }
    } catch (e, stackTrace) {
      _logger.logError(
        ErrorType.historySaveError,
        tag: _logTag,
        details: e.toString(),
        error: e,
        stackTrace: stackTrace,
      );
      return Result.failure(ErrorType.historySaveError, e.toString());
    }
  }

  @override
  Future<Result<List<CalculationHistory>>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_key);

      if (jsonString == null || jsonString.isEmpty) {
        _logger.logStorage('Histórico carregado', details: 'Vazio');
        return Result.success([]);
      }

      final result = _codec.decode(jsonString);

      if (result.isSuccess) {
        _logger.logStorage(
          'Histórico carregado',
          details: '${result.value.length} itens',
        );
        return Result.success(result.value);
      } else {
        _logger.warning(
          'Dados corrompidos detectados, limpando histórico',
          tag: _logTag,
        );
        await _clearCorruptedData(prefs);
        return Result.failure(result.error!, result.errorDetails);
      }
    } catch (e, stackTrace) {
      _logger.logError(
        ErrorType.historyLoadError,
        tag: _logTag,
        details: e.toString(),
        error: e,
        stackTrace: stackTrace,
      );
      return Result.failure(ErrorType.historyLoadError, e.toString());
    }
  }

  @override
  Future<Result<bool>> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final success = await prefs.remove(_key);

      if (success) {
        _logger.logStorage('Histórico limpo');
        return Result.success(true);
      } else {
        _logger.logStorage('Limpar histórico', success: false);
        return Result.failure(ErrorType.historyClearError);
      }
    } catch (e, stackTrace) {
      _logger.logError(
        ErrorType.historyClearError,
        tag: _logTag,
        details: e.toString(),
        error: e,
        stackTrace: stackTrace,
      );
      return Result.failure(ErrorType.historyClearError, e.toString());
    }
  }

  Future<void> _clearCorruptedData(SharedPreferences prefs) async {
    try {
      await prefs.remove(_key);
      _logger.debug('Dados corrompidos removidos', tag: _logTag);
    } catch (e) {
      _logger.warning(
        'Falha ao remover dados corrompidos: $e',
        tag: _logTag,
      );
    }
  }
}
