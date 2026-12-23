import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/utils/constants/app_scientific_strings.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';

extension ButtonSemanticLabelL10nExtension on AppLocalizations {
  String semanticLabelFor(String symbol) {
    switch (symbol) {
      case AppStrings.divisionSymbol:
        return semanticDivide;
      case AppStrings.multiplicationSymbol:
        return semanticMultiply;
      case AppStrings.subtractionSymbol:
        return semanticSubtract;
      case AppStrings.additionSymbol:
        return semanticAdd;
      case AppStrings.backspaceSymbol:
        return semanticBackspace;
      case AppStrings.percentSymbol:
        return semanticPercent;
      case AppStrings.toggleSignSymbol:
        return semanticToggleSign;
      case AppStrings.equalsButtonText:
        return semanticEquals;
      case AppStrings.clearButtonText:
        return semanticClear;
      case AppStrings.decimalSeparator:
        return semanticDecimalSeparator;
      case AppScientificStrings.sin:
        return semanticSin;
      case AppScientificStrings.cos:
        return semanticCos;
      case AppScientificStrings.tan:
        return semanticTan;
      case AppScientificStrings.sinInverse:
        return semanticArcsin;
      case AppScientificStrings.cosInverse:
        return semanticArccos;
      case AppScientificStrings.tanInverse:
        return semanticArctan;
      case AppScientificStrings.log:
        return semanticLog;
      case AppScientificStrings.ln:
        return semanticLn;
      case AppScientificStrings.exp10:
        return semanticExp10;
      case AppScientificStrings.expE:
        return semanticExpE;
      case AppScientificStrings.square:
        return semanticSquare;
      case AppScientificStrings.cube:
        return semanticCube;
      case AppScientificStrings.power:
        return semanticPower;
      case AppScientificStrings.cbrt:
        return semanticCubeRoot;
      case AppScientificStrings.sqrt:
        return semanticSqrt;
      case AppScientificStrings.reciprocal:
        return semanticReciprocal;
      case AppScientificStrings.absoluteValue:
        return semanticAbsoluteValue;
      case AppScientificStrings.factorial:
        return semanticFactorial;
      case AppScientificStrings.permutation:
        return semanticPermutation;
      case AppScientificStrings.pi:
        return semanticPi;
      case AppScientificStrings.euler:
        return semanticEuler;
      case AppScientificStrings.openParen:
        return semanticOpenParen;
      case AppScientificStrings.closeParen:
        return semanticCloseParen;
      case AppScientificStrings.memoryAdd:
        return semanticMemoryAdd;
      case AppScientificStrings.memorySubtract:
        return semanticMemorySubtract;
      case AppScientificStrings.memoryRecall:
        return semanticMemoryRecall;
      case AppScientificStrings.memoryClear:
        return semanticMemoryClear;
      default:
        return symbol;
    }
  }
}
