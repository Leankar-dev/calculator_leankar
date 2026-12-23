import 'dart:async';

import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/enums/operations_type.dart';
import 'package:calculator_05122025/domain/extensions/calculation_history_list_extension.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/domain/gateways/clipboard_gateway.dart';
import 'package:calculator_05122025/domain/repositories/history_repository.dart';
import 'package:calculator_05122025/domain/result.dart';
import 'package:calculator_05122025/domain/services/error_handler.dart';
import 'package:calculator_05122025/domain/services/history_load_tracker.dart';
import 'package:calculator_05122025/domain/services/number_parser.dart';
import 'package:calculator_05122025/domain/services/numeric_precision.dart';
import 'package:calculator_05122025/presentation/calculator/calculator_state.dart';
import 'package:calculator_05122025/presentation/shared/clipboard/paste_result.dart';
import 'package:calculator_05122025/presentation/shared/formatters/number_formatter.dart';
import 'package:calculator_05122025/presentation/shared/mixins/disposal_safe_notifier_mixin.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:flutter/foundation.dart';

const String _calculatorLogTag = 'CalculatorViewModel';
const String _clipboardLogTag = 'Clipboard';

class CalculatorViewModel extends ChangeNotifier
    with DisposalSafeNotifierMixin {
  static const Set<String> _emptyTypedValues = {
    '',
    AppStrings.subtractionSymbol,
    '${AppStrings.subtractionSymbol}${AppStrings.initialDisplayValue}',
  };

  final HistoryRepository _historyRepository;
  final ClipboardGateway _clipboard;
  final ErrorHandler _errorHandler;
  final AppLogger _logger;

  final HistoryLoadTracker _historyLoad = HistoryLoadTracker();

  CalculatorState _state = CalculatorState.initial();
  final StreamController<void> _inputRejectedController =
      StreamController<void>.broadcast();

  CalculatorViewModel({
    required this._historyRepository,
    required this._clipboard,
    required this._logger,
    ErrorHandler? errorHandler,
  }) : _errorHandler = errorHandler ?? ErrorHandler(logger: _logger);

  CalculatorState get state => _state;
  String get displayText => _state.displayText;
  List<CalculationHistory> get history => List.unmodifiable(_state.history);
  bool get isLoading => _state.isLoading;
  bool get hasError => _state.hasError;
  Stream<void> get inputRejected => _inputRejectedController.stream;

  String get expressionDisplay {
    if (_state.firstOperand.isEmpty || _state.currentOperation == null) {
      return '';
    }
    return '${_state.firstOperand} ${_state.currentOperation!.symbol}';
  }

  Future<void> loadHistory() async {
    _historyLoad.start(_state.history);
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    final result = await _historyRepository.load();
    if (!_historyLoad.isActive) return;
    final newEntries = _historyLoad.finish(_state.history);

    result.fold(
      onSuccess: (loadedHistory) {
        _state = _state.copyWith(
          history: newEntries.withOlderEntries(loadedHistory),
          isLoading: false,
        );
      },
      onFailure: (error, details) {
        _logger.warning(
          'Falha ao carregar histórico: ${error.fullMessage}',
          tag: _calculatorLogTag,
        );
        _state = _state.copyWith(isLoading: false);
      },
    );

    notifyListeners();

    if (newEntries.isNotEmpty) await _persistHistory();
  }

  void setOperationType(OperationsType operation) {
    if (_isErrorState()) {
      clearDisplay();
    }

    if (_state.firstOperand.isEmpty) {
      _promoteDisplayToFirstOperand();
    } else if (_state.hasPendingOperand) {
      _calculatePendingOperation();
      if (_isErrorState()) return;
      _promoteDisplayToFirstOperand();
    }

    _state = _state.copyWith(
      currentOperation: operation,
      shouldResetDisplay: true,
      hasPendingOperand: false,
    );
    notifyListeners();
  }

  void _promoteDisplayToFirstOperand() {
    final value = _resolveDisplayValue().valueOrNull;
    _state = _state.copyWith(
      firstOperand: _state.displayText,
      firstOperandValue: value,
      clearFirstOperandValue: value == null,
    );
  }

  void clearDisplay() {
    _state = _state.copyWith(
      hasError: false,
      displayText: AppStrings.initialDisplayValue,
      clearDisplayValue: true,
      firstOperand: '',
      clearFirstOperandValue: true,
      secondOperand: '',
      clearOperation: true,
      shouldResetDisplay: false,
      hasPendingOperand: false,
      clearErrorType: true,
    );
    notifyListeners();
  }

  void backspace() {
    if (_isErrorState()) {
      clearDisplay();
      return;
    }

    if (_state.shouldResetDisplay) {
      return;
    }

    final text = _state.displayText;
    final remaining = text.substring(0, text.length - 1);
    _showTypedText(
      _emptyTypedValues.contains(remaining)
          ? AppStrings.initialDisplayValue
          : remaining,
    );
  }

  void toggleSign() {
    if (_isErrorState()) return;

    if (_state.shouldResetDisplay) {
      _toggleShownValueSign();
    } else {
      _toggleTypedTextSign();
    }
  }

  void _toggleShownValueSign() {
    final value = _resolveDisplayValue().valueOrNull;
    if (value == null || value == 0) return;

    _showEnteredValue(-value);
    notifyListeners();
  }

  void _toggleTypedTextSign() {
    final text = _state.displayText;
    if (text == AppStrings.initialDisplayValue) return;

    _showTypedText(
      text.startsWith(AppStrings.subtractionSymbol)
          ? text.substring(AppStrings.subtractionSymbol.length)
          : '${AppStrings.subtractionSymbol}$text',
    );
  }

  void calculatePercentage() {
    if (_isErrorState()) return;

    final parseResult = _resolveDisplayValue();

    if (parseResult.isFailure) {
      _setErrorDisplay(parseResult.error!);
      return;
    }

    double value = parseResult.value;
    final operation = _state.currentOperation;

    if (_state.firstOperand.isNotEmpty &&
        operation != null &&
        operation.percentageIsRelativeToFirstOperand) {
      final firstResult = _resolveFirstOperandValue();

      if (firstResult.isFailure) {
        _setErrorDisplay(firstResult.error!);
        return;
      }

      value = (firstResult.value * value) / 100;
    } else {
      value = value / 100;
    }

    final validationResult = _errorHandler.validateCalculationResult(value);
    if (validationResult.isFailure) {
      _setErrorDisplay(validationResult.error!);
      return;
    }

    _showEnteredValue(value);

    _logger.logCalculation(
      operation: AppStrings.percentSymbol,
      firstOperand: _state.firstOperand.isEmpty
          ? _state.displayText
          : _state.firstOperand,
      secondOperand: parseResult.value.toString(),
      result: _state.displayText,
    );

    notifyListeners();
  }

  void appendNumber(String digit) {
    if (_state.shouldResetDisplay) {
      _showTypedText(digit);
      return;
    }

    if (!_errorHandler.isValidNumberInput(
      _state.displayText,
      digit,
      decimalSeparator: AppStrings.decimalSeparator,
    )) {
      _logger.debug('Entrada rejeitada: número muito longo', tag: 'Input');
      _inputRejectedController.add(null);
      return;
    }

    final replacesInitialZero =
        _state.displayText == AppStrings.initialDisplayValue &&
        digit != AppStrings.decimalSeparator;
    _showTypedText(replacesInitialZero ? digit : _state.displayText + digit);
  }

  void appendDecimal() {
    if (_state.shouldResetDisplay) {
      _showTypedText(
        '${AppStrings.initialDisplayValue}${AppStrings.decimalSeparator}',
      );
      return;
    }

    if (_state.displayText.contains(AppStrings.decimalSeparator)) return;

    _showTypedText(_state.displayText + AppStrings.decimalSeparator);
  }

  void _showTypedText(String text) {
    _state = _state.copyWith(
      hasError: false,
      clearErrorType: true,
      displayText: text,
      clearDisplayValue: true,
      shouldResetDisplay: false,
      hasPendingOperand: true,
    );
    notifyListeners();
  }

  void _showEnteredValue(double value) {
    _state = _state.copyWith(
      hasError: false,
      clearErrorType: true,
      displayText: _formatResult(value),
      displayValue: value,
      shouldResetDisplay: true,
      hasPendingOperand: true,
    );
  }

  Result<double> _resolveDisplayValue() {
    final exactValue = _state.displayValue;
    if (exactValue != null) return Result.success(exactValue);
    return _errorHandler.parseDouble(_state.displayText);
  }

  Result<double> _resolveFirstOperandValue() {
    final exactValue = _state.firstOperandValue;
    if (exactValue != null) return Result.success(exactValue);
    return _errorHandler.parseDouble(_state.firstOperand);
  }

  void _calculatePendingOperation() {
    final operation = _state.currentOperation;
    if (operation == null || _state.firstOperand.isEmpty) return;

    final secondOperand = _state.displayText;
    _state = _state.copyWith(secondOperand: secondOperand);

    final firstResult = _resolveFirstOperandValue();
    if (firstResult.isFailure) {
      _setErrorDisplay(firstResult.error!);
      return;
    }

    final secondResult = _resolveDisplayValue();
    if (secondResult.isFailure) {
      _setErrorDisplay(secondResult.error!);
      return;
    }

    final calculation = _applyOperation(
      operation,
      firstResult.value,
      secondResult.value,
    );
    if (calculation.isFailure) {
      _setErrorDisplay(calculation.error!);
      return;
    }

    final formatted = _formatResult(calculation.value);
    _state = _state.copyWith(
      displayText: formatted,
      displayValue: calculation.value,
    );

    _logger.logCalculation(
      operation: operation.symbol,
      firstOperand: _state.firstOperand,
      secondOperand: secondOperand,
      result: formatted,
    );
  }

  Result<double> _applyOperation(
    OperationsType operation,
    double first,
    double second,
  ) {
    switch (operation) {
      case OperationsType.addition:
        return _validateSum(first, second);
      case OperationsType.subtraction:
        return _validateSum(first, -second);
      case OperationsType.multiplication:
        return _errorHandler.validateCalculationResult(first * second);
      case OperationsType.division:
        return _errorHandler.safeDivide(first, second);
    }
  }

  Result<double> _validateSum(double left, double right) {
    return _errorHandler.validateCalculationResult(
      NumericPrecision.snapCancellationToZero(
        result: left + right,
        left: left,
        right: right,
      ),
    );
  }

  String _formatResult(double value) {
    return NumberFormatter.format(value);
  }

  Future<void> calculateResult() async {
    if (_state.currentOperation == null || _state.firstOperand.isEmpty) return;
    if (_isErrorState()) return;

    final expression =
        '${_state.firstOperand} ${_state.currentOperation!.symbol} ${_state.displayText}';
    _calculatePendingOperation();

    if (_isErrorState()) return;

    _addToHistory(expression, _state.displayText);

    _state = _state.copyWith(
      firstOperand: '',
      clearFirstOperandValue: true,
      secondOperand: '',
      clearOperation: true,
      shouldResetDisplay: true,
      hasPendingOperand: false,
    );
    notifyListeners();

    await _persistHistory();
  }

  void _addToHistory(String expression, String result) {
    final newEntry = CalculationHistory(
      expression: expression,
      result: result,
      timestamp: DateTime.now().toUtc(),
    );
    _state = _state.copyWith(
      history: _state.history.withEntryAtFront(newEntry),
    );
  }

  Future<void> _persistHistory() async {
    if (_historyLoad.isActive) return;

    final saveResult = await _historyRepository.save(_state.history);
    saveResult.fold(
      onSuccess: (_) =>
          _logger.debug('Histórico salvo', tag: _calculatorLogTag),
      onFailure: (e, d) => _logger.warning(
        'Falha ao salvar histórico: ${e.fullMessage}',
        tag: _calculatorLogTag,
      ),
    );
  }

  void useHistoryResult(CalculationHistory item) {
    final parsed = NumberParser.parse(item.result);
    _state = _state.copyWith(
      hasError: false,
      clearErrorType: true,
      displayText: parsed != null ? _formatResult(parsed) : item.result,
      displayValue: parsed,
      clearDisplayValue: parsed == null,
      firstOperand: '',
      clearFirstOperandValue: true,
      secondOperand: '',
      clearOperation: true,
      shouldResetDisplay: true,
      hasPendingOperand: false,
    );
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _historyLoad.cancel();
    _state = _state.copyWith(history: [], isLoading: false);
    notifyListeners();

    final result = await _historyRepository.clear();
    if (result.isFailure) {
      _logger.warning(
        'Falha ao limpar histórico: ${result.errorFullMessage}',
        tag: _calculatorLogTag,
      );
    }
  }

  Future<bool> copyToClipboard() async {
    if (_isErrorState()) {
      _logger.debug(
        'Tentativa de copiar em estado de erro',
        tag: _clipboardLogTag,
      );
      return false;
    }

    final valueResult = _resolveDisplayValue();
    if (valueResult.isFailure) return false;

    try {
      final copiedText = NumberFormatter.toCanonicalString(valueResult.value);
      await _clipboard.writeText(copiedText);
      _logger.info('Valor copiado: $copiedText', tag: _clipboardLogTag);
      return true;
    } catch (e) {
      _logger.warning('Falha ao copiar: $e', tag: _clipboardLogTag);
      return false;
    }
  }

  Future<PasteResult> pasteFromClipboard() async {
    try {
      final clipboardText = await _clipboard.readText();
      if (clipboardText == null || clipboardText.isEmpty) {
        _logger.debug('Área de transferência vazia', tag: _clipboardLogTag);
        return PasteResult.emptyClipboard;
      }

      final text = clipboardText.trim();
      if (NumberParser.isAmbiguousDotSeparated(text)) {
        _logger.debug(
          'Formato ambíguo para colar: $text',
          tag: _clipboardLogTag,
        );
        return PasteResult.ambiguousFormat;
      }

      final parsed = NumberParser.parse(text);

      if (parsed == null) {
        _logger.debug(
          'Valor inválido para colar: $text',
          tag: _clipboardLogTag,
        );
        return PasteResult.invalidFormat;
      }

      final validationResult = _errorHandler.validateCalculationResult(parsed);
      if (validationResult.isFailure) {
        _logger.debug('Valor fora dos limites: $text', tag: _clipboardLogTag);
        return PasteResult.outOfRange;
      }

      _showEnteredValue(parsed);
      _logger.info(
        'Valor colado: ${_state.displayText}',
        tag: _clipboardLogTag,
      );
      notifyListeners();
      return PasteResult.success;
    } catch (e) {
      _logger.warning('Falha ao colar: $e', tag: _clipboardLogTag);
      return PasteResult.invalidFormat;
    }
  }

  @override
  void dispose() {
    _inputRejectedController.close();
    super.dispose();
  }

  bool _isErrorState() => _state.hasError;

  void _setErrorDisplay(ErrorType errorType) {
    _state = _state.copyWith(
      hasError: true,
      displayText: AppStrings.initialDisplayValue,
      clearDisplayValue: true,
      firstOperand: '',
      clearFirstOperandValue: true,
      secondOperand: '',
      clearOperation: true,
      shouldResetDisplay: true,
      hasPendingOperand: false,
      errorType: errorType,
    );
    notifyListeners();
  }
}
