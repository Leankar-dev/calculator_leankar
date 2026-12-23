import 'package:calculator_05122025/domain/enums/scientific_error_type.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';

extension ScientificErrorTypeL10nExtension on ScientificErrorType {
  String displayMessage(AppLocalizations l10n) {
    switch (this) {
      case ScientificErrorType.syntaxError:
      case ScientificErrorType.emptyExpression:
        return l10n.scientificErrorSyntax;
      case ScientificErrorType.unbalancedParens:
        return l10n.scientificErrorParens;
      case ScientificErrorType.domainError:
        return l10n.scientificErrorDomain;
      case ScientificErrorType.factorialDomainError:
        return l10n.scientificErrorFactorialDomain;
      case ScientificErrorType.factorialOverflow:
        return l10n.scientificErrorFactorialOverflow;
      case ScientificErrorType.divisionByZero:
        return l10n.scientificErrorDivisionByZero;
      case ScientificErrorType.overflow:
        return l10n.scientificErrorOverflow;
    }
  }
}
