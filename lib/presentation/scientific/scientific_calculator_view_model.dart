import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/domain/entities/calculator_memory.dart';
import 'package:calculator_05122025/domain/entities/expression_draft.dart';
import 'package:calculator_05122025/domain/entities/expression_token.dart';
import 'package:calculator_05122025/domain/enums/angle_mode.dart';
import 'package:calculator_05122025/domain/enums/scientific_function_insertion.dart';
import 'package:calculator_05122025/domain/enums/scientific_function_type.dart';
import 'package:calculator_05122025/domain/exceptions/scientific_calculation_exception.dart';
import 'package:calculator_05122025/domain/extensions/calculation_history_list_extension.dart';
import 'package:calculator_05122025/domain/extensions/expression_token_extension.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/domain/gateways/clipboard_gateway.dart';
import 'package:calculator_05122025/domain/repositories/history_repository.dart';
import 'package:calculator_05122025/domain/services/expression_editor.dart';
import 'package:calculator_05122025/domain/services/expression_evaluator_service.dart';
import 'package:calculator_05122025/domain/services/expression_serializer.dart';
import 'package:calculator_05122025/domain/services/history_load_tracker.dart';
import 'package:calculator_05122025/domain/services/number_parser.dart';
import 'package:calculator_05122025/presentation/scientific/scientific_calculator_state.dart';
import 'package:calculator_05122025/presentation/shared/clipboard/paste_result.dart';
import 'package:calculator_05122025/presentation/shared/formatters/number_formatter.dart';
import 'package:calculator_05122025/presentation/shared/mixins/disposal_safe_notifier_mixin.dart';
import 'package:calculator_05122025/utils/constants/app_scientific_lexemes.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:flutter/foundation.dart';

class ScientificCalculatorViewModel extends ChangeNotifier
    with DisposalSafeNotifierMixin {
  final ExpressionEvaluatorService _evaluator;
  final AppLogger _logger;
  final HistoryRepository _historyRepository;
  final ClipboardGateway _clipboard;
  final ExpressionEditor _editor;

  static const String _logTag = 'ScientificCalculatorViewModel';

  final HistoryLoadTracker _historyLoad = HistoryLoadTracker();

  ScientificCalculatorState _state = ScientificCalculatorState.initial();

  ScientificCalculatorViewModel({
    required this._historyRepository,
    required this._clipboard,
    required this._logger,
    ExpressionEvaluatorService? evaluator,
    this._editor = const ExpressionEditor(),
  }) : _evaluator = evaluator ?? ExpressionEvaluatorService();

  ScientificCalculatorState get state => _state;

  List<CalculationHistory> get history => List.unmodifiable(_state.history);

  String get expressionDisplay {
    final draft = _state.draft;
    if (draft.tokens.isEmpty) return '';
    return ExpressionSerializer.serialize(draft.tokens, draft.currentInput);
  }

  String get resultDisplay => _state.resultDisplay;

  bool get isShiftActive => _state.isShiftActive;

  bool get isShiftLocked => _state.isShiftLocked;

  AngleMode get angleMode => _state.angleMode;

  bool get hasError => _state.hasError;

  void appendNumber(String digit) =>
      _editIfChanged((draft) => _editor.appendDigit(draft, digit));

  void appendDecimal() => _editIfChanged(_editor.appendDecimal);

  void calculatePercentage() {
    _resetExpressionIfInError();
    final value = NumberParser.parse(_state.currentInput);
    if (value == null) return;

    final percentage = NumberFormatter.toCanonicalString(_percentageOf(value));
    _edit((draft) => _editor.replaceInput(draft, percentage));
  }

  void openParen() => _edit(_editor.openParen);

  void closeParen() => _edit(_editor.closeParen);

  void appendFunction(ScientificFunctionType function) {
    _resetExpressionIfInError();
    if (function.insertion == ScientificFunctionInsertion.notInsertable) return;

    _resetShiftIfNotLocked();
    _edit((draft) => _editor.appendFunction(draft, function));
  }

  void appendConstant(String constant) =>
      _edit((draft) => _editor.appendConstant(draft, constant));

  void setBinaryOperator(String operator) {
    if (operator == AppScientificLexemes.power ||
        operator == AppScientificLexemes.permutation) {
      _resetShiftIfNotLocked();
    }
    _edit((draft) => _editor.applyBinaryOperator(draft, operator));
  }

  Future<void> calculateResult() async {
    if (_state.hasError) {
      return;
    }

    final draft = _editor.commitInput(_state.draft);
    if (draft.isEmpty) return;
    _state = _state.copyWith(draft: draft);

    final expression = ExpressionSerializer.serializeWithClosedParens(
      draft.tokens,
      draft.currentInput,
    );

    final isCalculation = !draft.tokens.isPlainNumber;
    var shouldPersistHistory = false;

    try {
      final result = _evaluator.evaluate(expression, _state.angleMode);
      final formatted = NumberFormatter.format(result);
      _state = _state.copyWith(
        draft: _editor.replaceInput(
          const ExpressionDraft(),
          NumberFormatter.toCanonicalString(result),
        ),
        resultDisplay: formatted,
        previewValue: result,
        history: isCalculation
            ? _state.history.withEntryAtFront(
                CalculationHistory(
                  expression: expression,
                  result: formatted,
                  timestamp: DateTime.now().toUtc(),
                ),
              )
            : _state.history,
      );
      _logger.debug(
        'Cálculo científico: $expression = $formatted',
        tag: _logTag,
      );
      shouldPersistHistory = isCalculation;
    } on ScientificCalculationException catch (e) {
      _state = _state.copyWith(
        hasError: true,
        errorType: e.errorType,
        draft: ExpressionDraft(tokens: draft.tokens),
        resultDisplay: AppStrings.initialDisplayValue,
        clearPreviewValue: true,
      );
      _logger.warning(
        'Erro no cálculo científico "$expression": ${e.errorType}',
        tag: _logTag,
      );
    }

    notifyListeners();

    if (shouldPersistHistory) {
      await _persistHistory();
    }
  }

  void toggleShift() {
    if (_state.isShiftLocked) {
      _state = _state.copyWith(isShiftActive: false, isShiftLocked: false);
    } else {
      _state = _state.copyWith(isShiftActive: !_state.isShiftActive);
    }
    notifyListeners();
  }

  void lockShift() {
    _state = _state.copyWith(isShiftActive: true, isShiftLocked: true);
    notifyListeners();
  }

  void toggleAngleMode() {
    _state = _state.copyWith(
      angleMode: _state.angleMode == AngleMode.deg
          ? AngleMode.rad
          : AngleMode.deg,
    );
    _notifyWithPreview();
  }

  void backspace() {
    final wasInError = _state.hasError;
    if (wasInError) {
      _clearErrorKeepingExpression();
    }

    final edited = _editor.removeLast(_state.draft);
    if (identical(edited, _state.draft)) {
      if (wasInError) notifyListeners();
      return;
    }
    _state = _state.copyWith(draft: edited);
    _notifyWithPreview();
  }

  void clearAll() {
    _resetCurrentExpression();
    notifyListeners();
  }

  void memoryAdd() => _updateMemoryWithPreview(_state.memory.add);

  void memorySubtract() => _updateMemoryWithPreview(_state.memory.subtract);

  void _updateMemoryWithPreview(
    CalculatorMemory Function(double value) operation,
  ) {
    final value = _state.previewValue;
    if (value == null) return;
    _state = _state.copyWith(memory: operation(value));
    notifyListeners();
  }

  void memoryRecall() {
    if (!_state.hasMemoryValue) return;
    final number = NumberFormatter.toCanonicalString(_state.memoryValue);
    _edit((draft) => _editor.appendNumber(draft, number));
  }

  void memoryClear() {
    _state = _state.copyWith(memory: const CalculatorMemory.empty());
    notifyListeners();
  }

  Future<bool> copyToClipboard() async {
    if (_state.hasError || _state.resultDisplay.isEmpty) {
      _logger.debug('Tentativa de copiar sem um resultado', tag: _logTag);
      return false;
    }
    try {
      final value = _state.previewValue;
      final copiedText = value == null
          ? _state.resultDisplay
          : NumberFormatter.toCanonicalString(value);
      await _clipboard.writeText(copiedText);
      _logger.info('Valor copiado: $copiedText', tag: _logTag);
      return true;
    } catch (e) {
      _logger.warning('Falha ao copiar: $e', tag: _logTag);
      return false;
    }
  }

  Future<PasteResult> pasteFromClipboard() async {
    try {
      final clipboardText = await _clipboard.readText();
      if (clipboardText == null || clipboardText.isEmpty) {
        _logger.debug('Área de transferência vazia', tag: _logTag);
        return PasteResult.emptyClipboard;
      }

      final text = clipboardText.trim();
      if (NumberParser.isAmbiguousDotSeparated(text)) {
        _logger.debug('Formato ambíguo para colar: $text', tag: _logTag);
        return PasteResult.ambiguousFormat;
      }

      final parsed = NumberParser.parse(text);

      if (parsed == null) {
        _logger.debug('Valor inválido para colar: $text', tag: _logTag);
        return PasteResult.invalidFormat;
      }

      _resetExpressionIfInError();
      _state = _state.copyWith(
        draft: _editor.replaceInput(
          _state.draft,
          NumberFormatter.toCanonicalString(parsed),
        ),
      );
      _logger.info('Valor colado: ${_state.currentInput}', tag: _logTag);
      _notifyWithPreview();
      return PasteResult.success;
    } catch (e) {
      _logger.warning('Falha ao colar: $e', tag: _logTag);
      return PasteResult.invalidFormat;
    }
  }

  Future<void> loadHistory() async {
    _historyLoad.start(_state.history);

    final result = await _historyRepository.load();
    if (!_historyLoad.isActive) return;
    final newEntries = _historyLoad.finish(_state.history);

    result.fold(
      onSuccess: (loadedHistory) {
        _state = _state.copyWith(
          history: newEntries.withOlderEntries(loadedHistory),
        );
      },
      onFailure: (error, details) {
        _logger.warning(
          'Falha ao carregar histórico científico: ${error.fullMessage}',
          tag: _logTag,
        );
      },
    );

    notifyListeners();

    if (newEntries.isNotEmpty) await _persistHistory();
  }

  void useHistoryResult(CalculationHistory item) {
    final parsed = NumberParser.parse(item.result);
    _state = _state.copyWith(
      draft: _editor.replaceInput(
        const ExpressionDraft(),
        parsed != null
            ? NumberFormatter.toCanonicalString(parsed)
            : item.result,
      ),
      resultDisplay: item.result,
      previewValue: parsed,
      clearPreviewValue: parsed == null,
      hasError: false,
      clearErrorType: true,
    );
    notifyListeners();
  }

  Future<void> clearHistory() async {
    _historyLoad.cancel();
    _state = _state.copyWith(history: const []);
    notifyListeners();

    final result = await _historyRepository.clear();
    if (result.isFailure) {
      _logger.warning(
        'Falha ao limpar histórico científico: ${result.errorFullMessage}',
        tag: _logTag,
      );
    }
  }

  Future<void> _persistHistory() async {
    if (_historyLoad.isActive) return;

    final saveResult = await _historyRepository.save(_state.history);
    saveResult.fold(
      onSuccess: (_) =>
          _logger.debug('Histórico científico salvo', tag: _logTag),
      onFailure: (error, details) => _logger.warning(
        'Falha ao salvar histórico científico: ${error.fullMessage}',
        tag: _logTag,
      ),
    );
  }

  void _edit(ExpressionDraft Function(ExpressionDraft draft) change) {
    _resetExpressionIfInError();
    _state = _state.copyWith(draft: change(_state.draft));
    _notifyWithPreview();
  }

  void _editIfChanged(ExpressionDraft Function(ExpressionDraft draft) change) {
    _resetExpressionIfInError();
    final edited = change(_state.draft);
    if (identical(edited, _state.draft)) return;
    _state = _state.copyWith(draft: edited);
    _notifyWithPreview();
  }

  double _percentageOf(double value) {
    final totalTokens = _state.draft.tokensBeforePendingAdditiveOperator;
    final runningTotal = totalTokens == null
        ? null
        : _tryEvaluate(totalTokens, '');
    return (runningTotal ?? 1) * value / 100;
  }

  void _notifyWithPreview() {
    _applyPreview();
    notifyListeners();
  }

  void _applyPreview() {
    final draft = _state.draft;
    if (draft.isEmpty) {
      if (_state.resultDisplay != AppStrings.initialDisplayValue) {
        _state = _state.copyWith(
          resultDisplay: AppStrings.initialDisplayValue,
          clearPreviewValue: true,
        );
      }
      return;
    }
    if (draft.isIncomplete) return;

    final value = _tryEvaluate(draft.tokens, draft.currentInput);
    _state = _state.copyWith(
      resultDisplay: value == null ? '' : NumberFormatter.format(value),
      previewValue: value,
      clearPreviewValue: value == null,
    );
  }

  double? _tryEvaluate(List<ExpressionToken> tokens, String currentInput) {
    final expression = ExpressionSerializer.serializeWithClosedParens(
      tokens,
      currentInput,
    );
    try {
      return _evaluator.evaluate(expression, _state.angleMode);
    } on ScientificCalculationException {
      return null;
    }
  }

  void _resetShiftIfNotLocked() {
    if (_state.isShiftActive && !_state.isShiftLocked) {
      _state = _state.copyWith(isShiftActive: false);
    }
  }

  void _resetExpressionIfInError() {
    if (_state.hasError) {
      _resetCurrentExpression();
    }
  }

  void _clearErrorKeepingExpression() {
    _state = _state.copyWith(
      hasError: false,
      clearErrorType: true,
      resultDisplay: AppStrings.initialDisplayValue,
    );
  }

  void _resetCurrentExpression() {
    _state = _state.copyWith(
      draft: const ExpressionDraft(),
      resultDisplay: AppStrings.initialDisplayValue,
      clearPreviewValue: true,
      hasError: false,
      clearErrorType: true,
    );
  }
}
