import 'package:calculator_05122025/domain/enums/imc_error_type.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';

extension ImcErrorTypeL10nExtension on ImcErrorType {
  String localizedMessage(AppLocalizations l10n) => switch (this) {
    ImcErrorType.invalidWeight => l10n.imcInvalidWeightError,
    ImcErrorType.invalidHeight => l10n.imcInvalidHeightError,
    ImcErrorType.calculationError => l10n.imcCalculationError,
  };
}
