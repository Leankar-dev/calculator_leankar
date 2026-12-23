import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/domain/result.dart';
import 'package:calculator_05122025/domain/services/number_parser.dart';
import 'package:calculator_05122025/domain/services/numeric_input_policy.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';

const String _calculationLogTag = 'Calculation';

class ErrorHandler {
  static const NumericInputPolicy _inputPolicy = NumericInputPolicy();

  final AppLogger _logger;

  const ErrorHandler({required this._logger});

  Result<double> validateCalculationResult(double value) {
    if (value.isNaN) {
      _logger.logError(
        ErrorType.notANumber,
        tag: _calculationLogTag,
        details: 'Resultado: $value',
      );
      return Result.failure(ErrorType.notANumber);
    }

    if (value.isInfinite) {
      _logger.logError(
        ErrorType.infinity,
        tag: _calculationLogTag,
        details: 'Resultado: $value',
      );
      return Result.failure(ErrorType.infinity);
    }

    if (value.abs() > AppStrings.maxDisplayValue) {
      _logger.logError(
        ErrorType.overflow,
        tag: _calculationLogTag,
        details: 'Valor: $value',
      );
      return Result.failure(ErrorType.overflow);
    }

    return Result.success(value);
  }

  Result<double> parseDouble(String value) {
    if (value.isEmpty) {
      return Result.failure(
        ErrorType.invalidNumber,
        'Valor vazio não pode ser convertido',
      );
    }

    final parsed = NumberParser.parse(value);

    if (parsed == null) {
      _logger.logError(
        ErrorType.invalidNumber,
        tag: 'Parse',
        details: 'Não foi possível converter: $value',
      );
      return Result.failure(
        ErrorType.invalidNumber,
        'Não foi possível converter: $value',
      );
    }

    return Result.success(parsed);
  }

  Result<double> safeDivide(double dividend, double divisor) {
    if (divisor == 0) {
      _logger.logError(
        ErrorType.divisionByZero,
        tag: _calculationLogTag,
        details: '$dividend / $divisor',
      );
      return Result.failure(ErrorType.divisionByZero);
    }

    final result = dividend / divisor;
    return validateCalculationResult(result);
  }

  bool isValidNumberInput(
    String currentDisplay,
    String newDigit, {
    String decimalSeparator = AppStrings.decimalSeparator,
  }) {
    if (newDigit == decimalSeparator) {
      if (currentDisplay.contains(decimalSeparator)) {
        _logger.debug(
          'Tentativa de adicionar segundo separador decimal',
          tag: 'Input',
        );
        return false;
      }
    }

    if (!_inputPolicy.accepts(
      currentInput: currentDisplay,
      character: newDigit,
    )) {
      _logger.debug(
        'Número muito longo: $currentDisplay$newDigit',
        tag: 'Input',
      );
      return false;
    }

    return true;
  }
}
