// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get calculatorPageTitle => 'CALCULATOR';

  @override
  String get imcPageTitle => 'Calculateur IMC';

  @override
  String get settingsPageTitle => 'Paramètres';

  @override
  String get drawerItemHistory => 'Historique';

  @override
  String get drawerItemImc => 'Calculateur IMC';

  @override
  String get drawerItemSettings => 'Paramètres';

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyClearButton => 'Effacer';

  @override
  String get historyEmptyMessage => 'Pas d\'historique de calculs';

  @override
  String get historyClearConfirmTitle => 'Effacer l\'historique ?';

  @override
  String get historyClearConfirmBody =>
      'Tous les calculs enregistrés seront supprimés. Cette action est irréversible.';

  @override
  String get snackbarValueCopied => 'Valeur copiée';

  @override
  String get snackbarEmptyClipboard => 'Presse-papiers vide';

  @override
  String get snackbarInvalidPaste => 'Valeur invalide à coller';

  @override
  String get snackbarAmbiguousPaste =>
      'Format ambigu. Utilisez la virgule pour les décimales.';

  @override
  String get snackbarOutOfRange => 'Valeur hors des limites autorisées';

  @override
  String get errorDivisionByZero => 'Err: Div/0';

  @override
  String get errorInfinity => 'Err: Infini';

  @override
  String get errorNan => 'Err: Invalide';

  @override
  String get errorOverflow => 'Err: Overflow';

  @override
  String get errorGeneric => 'Erreur';

  @override
  String get settingsAppearanceSection => 'APPARENCE';

  @override
  String get themeOptionSystem => 'Système';

  @override
  String get themeOptionLight => 'Clair';

  @override
  String get themeOptionDark => 'Sombre';

  @override
  String get settingsLanguageSection => 'LANGUE';

  @override
  String get settingsAdsSection => 'PUBLICITÉS';

  @override
  String get settingsAdsConsentTitle => 'Afficher les publicités';

  @override
  String get settingsAdsConsentDescription =>
      'Les publicités maintiennent l\'app gratuite. Vous pouvez modifier ce choix à tout moment.';

  @override
  String get settingsAboutSection => 'À PROPOS';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get settingsDeveloperLabel => 'Développeur';

  @override
  String get settingsEmailLabel => 'E-mail';

  @override
  String get websiteOpenError => 'Impossible d\'ouvrir le site web';

  @override
  String get settingsWebsiteLabel => 'Site web';

  @override
  String get imcWeightLabel => 'Poids';

  @override
  String get imcHeightLabel => 'Taille';

  @override
  String get imcCalculateButton => 'Calculer IMC';

  @override
  String get imcResetTooltip => 'Effacer les champs';

  @override
  String get imcInvalidWeightError =>
      'Poids invalide. Entrez entre 1 et 500 kg.';

  @override
  String get imcInvalidHeightError =>
      'Taille invalide. Entrez entre 50 et 250 cm.';

  @override
  String get imcDisclaimer =>
      'Référence pour adultes. Ne remplace pas l\'évaluation d\'un professionnel de santé.';

  @override
  String get imcCalculationError => 'Erreur de calcul. Vérifiez les valeurs.';

  @override
  String get imcIdealWeightTitle => 'POIDS IDÉAL';

  @override
  String get imcIdealWeightRangeLabel => 'Plage saine';

  @override
  String get imcIdealWeightStatusLabel => 'Statut';

  @override
  String get imcIdealWeightDiffLabel => 'Différence';

  @override
  String get imcIdealWeightOnRange => 'Dans la plage idéale';

  @override
  String get imcIdealWeightAbove => 'Au-dessus de l\'idéal';

  @override
  String get imcIdealWeightBelow => 'En dessous de l\'idéal';

  @override
  String get imcClassificationTableTitle => 'CLASSIFICATION DE L\'OMS';

  @override
  String get imcClassificationUnderweight => 'Insuffisance pondérale';

  @override
  String get imcClassificationNormal => 'Poids normal';

  @override
  String get imcClassificationOverweight => 'Surpoids';

  @override
  String get imcClassificationObesityI => 'Obésité Grade I';

  @override
  String get imcClassificationObesityII => 'Obésité Grade II';

  @override
  String get imcClassificationObesityIII => 'Obésité Grade III';

  @override
  String get semanticDivide => 'Diviser';

  @override
  String get semanticMultiply => 'Multiplier';

  @override
  String get semanticSubtract => 'Soustraire';

  @override
  String get semanticAdd => 'Ajouter';

  @override
  String get semanticBackspace => 'Supprimer le dernier chiffre';

  @override
  String get semanticPercent => 'Pourcentage';

  @override
  String get semanticToggleSign => 'Changer le signe';

  @override
  String get semanticEquals => 'Calculer le résultat';

  @override
  String get semanticClear => 'Tout effacer';

  @override
  String get semanticDecimalSeparator => 'Séparateur décimal';

  @override
  String get semanticDisplay => 'Écran';

  @override
  String get adConsentDialogTitle => 'Confidentialité et Publicités';

  @override
  String get adConsentDialogBody =>
      'Cette app affiche des publicités pour rester gratuite. Si vous acceptez, Unity, qui fournit les publicités, pourra collecter et partager votre identifiant publicitaire, votre adresse IP, votre position approximative, vos interactions avec les publicités et des données sur l\'appareil, l\'utilisation et le diagnostic, à des fins de publicité, d\'analyse et de prévention des fraudes. Si vous refusez, aucune publicité ne s\'affiche. Vous pouvez modifier votre choix dans Paramètres.';

  @override
  String get privacyPolicyLabel => 'Politique de confidentialité';

  @override
  String get privacyPolicyUrl =>
      'https://leankar-dev.github.io/calculator-leankar-privacy/#politique-de-confidentialité--calculator-leankar';

  @override
  String get adConsentAccept => 'Accepter';

  @override
  String get adConsentDecline => 'Refuser';

  @override
  String get adLoadingPlaceholder => 'Chargement de la publicité...';

  @override
  String get adUnavailable => 'Publicité indisponible';

  @override
  String get drawerItemScientific => 'Calculatrice Scientifique';

  @override
  String get scientificPageTitle => 'Calculatrice Scientifique';

  @override
  String get scientificAngleModeDeg => 'DEG';

  @override
  String get scientificAngleModeRad => 'RAD';

  @override
  String get scientificShift => 'SHIFT';

  @override
  String get scientificMemoryAdd => 'Ajouter à la Mémoire';

  @override
  String get scientificMemorySubtract => 'Soustraire de la Mémoire';

  @override
  String get scientificMemoryRecall => 'Rappeler la Mémoire';

  @override
  String get scientificMemoryClear => 'Effacer la Mémoire';

  @override
  String get scientificErrorSyntax => 'Erreur de syntaxe';

  @override
  String get scientificErrorParens => 'Parenthèses non équilibrées';

  @override
  String get scientificErrorDomain => 'Erreur de domaine mathématique';

  @override
  String get scientificErrorFactorialDomain =>
      'La factorielle nécessite un entier non négatif';

  @override
  String get scientificErrorFactorialOverflow =>
      'Valeur trop grande pour la factorielle';

  @override
  String get scientificErrorDivisionByZero => 'Division par zéro';

  @override
  String get scientificErrorOverflow => 'Résultat trop grand';

  @override
  String get semanticSin => 'Sinus';

  @override
  String get semanticCos => 'Cosinus';

  @override
  String get semanticTan => 'Tangente';

  @override
  String get semanticArcsin => 'Arc sinus';

  @override
  String get semanticArccos => 'Arc cosinus';

  @override
  String get semanticArctan => 'Arc tangente';

  @override
  String get semanticLog => 'Logarithme base 10';

  @override
  String get semanticLn => 'Logarithme népérien';

  @override
  String get semanticExp10 => '10 puissance x';

  @override
  String get semanticExpE => 'E puissance x';

  @override
  String get semanticSquare => 'Au carré';

  @override
  String get semanticCube => 'Au cube';

  @override
  String get semanticPower => 'X puissance y';

  @override
  String get semanticCubeRoot => 'Racine cubique';

  @override
  String get semanticSqrt => 'Racine carrée';

  @override
  String get semanticReciprocal => 'Un divisé par x';

  @override
  String get semanticAbsoluteValue => 'Valeur absolue';

  @override
  String get semanticFactorial => 'Factorielle';

  @override
  String get semanticPermutation => 'Permutation';

  @override
  String get semanticPi => 'Pi';

  @override
  String get semanticEuler => 'Nombre d\'Euler';

  @override
  String get semanticOpenParen => 'Parenthèse ouvrante';

  @override
  String get semanticCloseParen => 'Parenthèse fermante';

  @override
  String get semanticMemoryAdd => 'Ajouter à la mémoire';

  @override
  String get semanticMemorySubtract => 'Soustraire de la mémoire';

  @override
  String get semanticMemoryRecall => 'Rappeler la mémoire';

  @override
  String get semanticMemoryClear => 'Effacer la mémoire';

  @override
  String get semanticAngleModeToggle => 'Changer le mode d\'angle';

  @override
  String get splashTagline => 'Calculez tout. Dans une seule appli.';

  @override
  String get splashSemanticLabel => 'Calculator Leankar, chargement';
}
