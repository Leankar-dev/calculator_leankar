import 'package:calculator_05122025/domain/constants/imc_limits.dart';
import 'package:calculator_05122025/domain/entities/imc_result.dart';
import 'package:calculator_05122025/domain/enums/imc_error_type.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/presentation/imc/imc_state.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:flutter/foundation.dart';

class ImcViewModel extends ChangeNotifier {
  ImcViewModel({required this._logger});

  static const String _logTag = 'ImcViewModel';

  final AppLogger _logger;

  ImcState _state = const ImcState();

  ImcState get state => _state;
  String get weightInput => _state.weightInput;
  String get heightInput => _state.heightInput;
  ImcResult? get result => _state.result;
  ImcErrorType? get errorType => _state.errorType;
  bool get hasResult => result != null;
  bool get hasError => errorType != null;
  bool get hasWeightError => errorType == ImcErrorType.invalidWeight;
  bool get hasHeightError => errorType == ImcErrorType.invalidHeight;

  void setWeight(String value) {
    _update(
      _state.copyWith(
        weightInput: value,
        clearResult: true,
        clearErrorType: true,
      ),
    );
  }

  void setHeight(String value) {
    _update(
      _state.copyWith(
        heightInput: value,
        clearResult: true,
        clearErrorType: true,
      ),
    );
  }

  void calculate() {
    final weight = _parseDecimal(weightInput);
    if (weight == null || !_isValidWeight(weight)) {
      _update(_state.copyWith(errorType: ImcErrorType.invalidWeight));
      return;
    }

    final height = _parseDecimal(heightInput);
    if (height == null || !_isValidHeight(height)) {
      _update(_state.copyWith(errorType: ImcErrorType.invalidHeight));
      return;
    }

    _update(_calculatedState(weightKg: weight, heightCm: height));
  }

  void reset() => _update(const ImcState());

  ImcState _calculatedState({
    required double weightKg,
    required double heightCm,
  }) {
    try {
      final result = ImcResult.calculate(
        weightKg: weightKg,
        heightCm: heightCm,
      );
      _logger.info('IMC calculado: ${result.imc}', tag: _logTag);
      return _state.copyWith(result: result, clearErrorType: true);
    } catch (e, stackTrace) {
      _logger.error(
        'Erro no cálculo de IMC',
        tag: _logTag,
        error: e,
        stackTrace: stackTrace,
      );
      return _state.copyWith(errorType: ImcErrorType.calculationError);
    }
  }

  void _update(ImcState newState) {
    _state = newState;
    notifyListeners();
  }

  double? _parseDecimal(String input) => double.tryParse(
    input.replaceAll(
      AppStrings.decimalSeparator,
      AppStrings.canonicalDecimalPoint,
    ),
  );

  bool _isValidWeight(double weightKg) =>
      weightKg >= ImcLimits.minWeightKg && weightKg <= ImcLimits.maxWeightKg;

  bool _isValidHeight(double heightCm) =>
      heightCm >= ImcLimits.minHeightCm && heightCm <= ImcLimits.maxHeightCm;
}
