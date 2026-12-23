import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/enums/operations_type.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';

class CalculatorState {
  final String displayText;
  final double? displayValue;
  final String firstOperand;
  final double? firstOperandValue;
  final String secondOperand;
  final OperationsType? currentOperation;
  final bool shouldResetDisplay;
  final bool hasPendingOperand;
  final List<CalculationHistory> history;
  final bool isLoading;
  final bool hasError;
  final ErrorType? errorType;

  const CalculatorState({
    required this.displayText,
    this.displayValue,
    required this.firstOperand,
    this.firstOperandValue,
    required this.secondOperand,
    this.currentOperation,
    required this.shouldResetDisplay,
    required this.hasPendingOperand,
    required this.history,
    required this.isLoading,
    required this.hasError,
    this.errorType,
  });

  static CalculatorState initial() => const CalculatorState(
    displayText: AppStrings.initialDisplayValue,
    firstOperand: '',
    secondOperand: '',
    currentOperation: null,
    shouldResetDisplay: false,
    hasPendingOperand: false,
    history: [],
    isLoading: false,
    hasError: false,
    errorType: null,
  );

  CalculatorState copyWith({
    String? displayText,
    double? displayValue,
    bool clearDisplayValue = false,
    String? firstOperand,
    double? firstOperandValue,
    bool clearFirstOperandValue = false,
    String? secondOperand,
    OperationsType? currentOperation,
    bool clearOperation = false,
    bool? shouldResetDisplay,
    bool? hasPendingOperand,
    List<CalculationHistory>? history,
    bool? isLoading,
    bool? hasError,
    ErrorType? errorType,
    bool clearErrorType = false,
  }) {
    return CalculatorState(
      displayText: displayText ?? this.displayText,
      displayValue: clearDisplayValue
          ? null
          : (displayValue ?? this.displayValue),
      firstOperand: firstOperand ?? this.firstOperand,
      firstOperandValue: clearFirstOperandValue
          ? null
          : (firstOperandValue ?? this.firstOperandValue),
      secondOperand: secondOperand ?? this.secondOperand,
      currentOperation: clearOperation
          ? null
          : (currentOperation ?? this.currentOperation),
      shouldResetDisplay: shouldResetDisplay ?? this.shouldResetDisplay,
      hasPendingOperand: hasPendingOperand ?? this.hasPendingOperand,
      history: history ?? this.history,
      isLoading: isLoading ?? this.isLoading,
      hasError: hasError ?? this.hasError,
      errorType: clearErrorType ? null : (errorType ?? this.errorType),
    );
  }
}
