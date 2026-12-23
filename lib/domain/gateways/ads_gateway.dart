import 'package:calculator_05122025/domain/result.dart';

abstract interface class AdsGateway {
  bool get isSupported;

  Future<void> applyConsent({required bool accepted});

  Future<Result<bool>> initialize();
}
