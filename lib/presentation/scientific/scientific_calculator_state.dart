import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/domain/entities/calculator_memory.dart';
import 'package:calculator_05122025/domain/entities/expression_draft.dart';
import 'package:calculator_05122025/domain/enums/angle_mode.dart';
import 'package:calculator_05122025/domain/enums/scientific_error_type.dart';

class ScientificCalculatorState {
  final ExpressionDraft draft;
  final String resultDisplay;
  final double? previewValue;
  final AngleMode angleMode;
  final bool isShiftActive;
  final bool isShiftLocked;
  final CalculatorMemory memory;
  final bool hasError;
  final ScientificErrorType? errorType;
  final List<CalculationHistory> history;

  const ScientificCalculatorState({
    required this.draft,
    required this.resultDisplay,
    this.previewValue,
    required this.angleMode,
    required this.isShiftActive,
    required this.isShiftLocked,
    required this.memory,
    required this.hasError,
    this.errorType,
    required this.history,
  });

  String get currentInput => draft.currentInput;
  double get memoryValue => memory.value;
  bool get hasMemoryValue => memory.hasValue;

  static ScientificCalculatorState initial() => const ScientificCalculatorState(
    draft: ExpressionDraft(),
    resultDisplay: '0',
    angleMode: AngleMode.deg,
    isShiftActive: false,
    isShiftLocked: false,
    memory: CalculatorMemory.empty(),
    hasError: false,
    errorType: null,
    history: [],
  );

  ScientificCalculatorState copyWith({
    ExpressionDraft? draft,
    String? resultDisplay,
    double? previewValue,
    bool clearPreviewValue = false,
    AngleMode? angleMode,
    bool? isShiftActive,
    bool? isShiftLocked,
    CalculatorMemory? memory,
    bool? hasError,
    ScientificErrorType? errorType,
    bool clearErrorType = false,
    List<CalculationHistory>? history,
  }) {
    return ScientificCalculatorState(
      draft: draft ?? this.draft,
      resultDisplay: resultDisplay ?? this.resultDisplay,
      previewValue: clearPreviewValue
          ? null
          : (previewValue ?? this.previewValue),
      angleMode: angleMode ?? this.angleMode,
      isShiftActive: isShiftActive ?? this.isShiftActive,
      isShiftLocked: isShiftLocked ?? this.isShiftLocked,
      memory: memory ?? this.memory,
      hasError: hasError ?? this.hasError,
      errorType: clearErrorType ? null : (errorType ?? this.errorType),
      history: history ?? this.history,
    );
  }
}
