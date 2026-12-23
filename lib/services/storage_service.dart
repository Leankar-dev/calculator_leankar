import 'package:calculator_05122025/data/history/calculation_history_codec.dart';
import 'package:calculator_05122025/models/calculation_history.dart';
import 'package:calculator_05122025/services/logger_service.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:calculator_05122025/utils/enums/error_type.dart';
import 'package:calculator_05122025/utils/result.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _storageServiceLogTag = 'StorageService';

class StorageService {
  StorageService({CalculationHistoryCodec? codec, LoggerService? logger})
    : _logger = logger ?? LoggerService.instance,
      _codec =
          codec ??
          CalculationHistoryCodec(logger: logger ?? LoggerService.instance);

  static const String _historyKey = AppStrings.prefHistoryKey;

  final LoggerService _logger;
  final CalculationHistoryCodec _codec;

  Future<Result<bool>> saveHistory(
    List<CalculationHistory> history, {
    String key = _historyKey,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = _codec.encode(history);
      final success = await prefs.setString(key, jsonString);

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
        tag: _storageServiceLogTag,
        details: e.toString(),
        error: e,
        stackTrace: stackTrace,
      );
      return Result.failure(ErrorType.historySaveError, e.toString());
    }
  }

  Future<Result<List<CalculationHistory>>> loadHistory({
    String key = _historyKey,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(key);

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
          tag: _storageServiceLogTag,
        );
        await _clearCorruptedData(prefs, key);
        return Result.failure(result.error!, result.errorDetails);
      }
    } catch (e, stackTrace) {
      _logger.logError(
        ErrorType.historyLoadError,
        tag: _storageServiceLogTag,
        details: e.toString(),
        error: e,
        stackTrace: stackTrace,
      );
      return Result.failure(ErrorType.historyLoadError, e.toString());
    }
  }

  Future<Result<bool>> clearHistory({String key = _historyKey}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final success = await prefs.remove(key);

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
        tag: _storageServiceLogTag,
        details: e.toString(),
        error: e,
        stackTrace: stackTrace,
      );
      return Result.failure(ErrorType.historyClearError, e.toString());
    }
  }

  Future<void> _clearCorruptedData(SharedPreferences prefs, String key) async {
    try {
      await prefs.remove(key);
      _logger.debug('Dados corrompidos removidos', tag: _storageServiceLogTag);
    } catch (e) {
      _logger.warning(
        'Falha ao remover dados corrompidos: $e',
        tag: _storageServiceLogTag,
      );
    }
  }
}
