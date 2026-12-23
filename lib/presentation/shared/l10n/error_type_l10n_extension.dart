import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';

extension ErrorTypeL10nExtension on ErrorType {
  String displayMessage(AppLocalizations l10n) {
    switch (this) {
      case ErrorType.divisionByZero:
        return l10n.errorDivisionByZero;
      case ErrorType.infinity:
        return l10n.errorInfinity;
      case ErrorType.notANumber:
        return l10n.errorNan;
      case ErrorType.overflow:
        return l10n.errorOverflow;
      default:
        return l10n.errorGeneric;
    }
  }
}
