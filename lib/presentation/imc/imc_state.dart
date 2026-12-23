import 'package:calculator_05122025/domain/entities/imc_result.dart';
import 'package:calculator_05122025/domain/enums/imc_error_type.dart';

final class ImcState {
  final String weightInput;
  final String heightInput;
  final ImcResult? result;
  final ImcErrorType? errorType;

  const ImcState({
    this.weightInput = '',
    this.heightInput = '',
    this.result,
    this.errorType,
  });

  ImcState copyWith({
    String? weightInput,
    String? heightInput,
    ImcResult? result,
    bool clearResult = false,
    ImcErrorType? errorType,
    bool clearErrorType = false,
  }) {
    return ImcState(
      weightInput: weightInput ?? this.weightInput,
      heightInput: heightInput ?? this.heightInput,
      result: clearResult ? null : (result ?? this.result),
      errorType: clearErrorType ? null : (errorType ?? this.errorType),
    );
  }
}
