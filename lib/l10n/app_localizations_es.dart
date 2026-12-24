// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get calculatorPageTitle => 'CALCULATOR';

  @override
  String get imcPageTitle => 'Calculadora IMC';

  @override
  String get settingsPageTitle => 'Configuración';

  @override
  String get drawerItemHistory => 'Historial';

  @override
  String get drawerItemImc => 'Calculadora IMC';

  @override
  String get drawerItemSettings => 'Configuración';

  @override
  String get historyTitle => 'Historial';

  @override
  String get historyClearButton => 'Borrar';

  @override
  String get historyEmptyMessage => 'Sin historial de cálculos';

  @override
  String get historyClearConfirmTitle => '¿Borrar el historial?';

  @override
  String get historyClearConfirmBody =>
      'Se eliminarán todos los cálculos guardados. Esta acción no se puede deshacer.';

  @override
  String get snackbarValueCopied => 'Valor copiado';

  @override
  String get snackbarEmptyClipboard => 'Portapapeles vacío';

  @override
  String get snackbarInvalidPaste => 'Valor inválido para pegar';

  @override
  String get snackbarAmbiguousPaste =>
      'Formato ambiguo. Use coma para los decimales.';

  @override
  String get snackbarOutOfRange => 'Valor fuera del rango permitido';

  @override
  String get errorDivisionByZero => 'Error: Div/0';

  @override
  String get errorInfinity => 'Error: Infinito';

  @override
  String get errorNan => 'Error: Inválido';

  @override
  String get errorOverflow => 'Error: Overflow';

  @override
  String get errorGeneric => 'Error';

  @override
  String get settingsAppearanceSection => 'APARIENCIA';

  @override
  String get themeOptionSystem => 'Sistema';

  @override
  String get themeOptionLight => 'Claro';

  @override
  String get themeOptionDark => 'Oscuro';

  @override
  String get settingsLanguageSection => 'IDIOMA';

  @override
  String get settingsAdsSection => 'ANUNCIOS';

  @override
  String get settingsAdsConsentTitle => 'Mostrar anuncios';

  @override
  String get settingsAdsConsentDescription =>
      'Los anuncios mantienen la app gratuita. Puede cambiar esta elección en cualquier momento.';

  @override
  String get settingsAboutSection => 'SOBRE LA APP';

  @override
  String get settingsVersionLabel => 'Versión';

  @override
  String get settingsDeveloperLabel => 'Desarrollador';

  @override
  String get settingsEmailLabel => 'E-mail';

  @override
  String get websiteOpenError => 'No se pudo abrir el sitio web';

  @override
  String get settingsWebsiteLabel => 'Sitio web';

  @override
  String get imcWeightLabel => 'Peso';

  @override
  String get imcHeightLabel => 'Altura';

  @override
  String get imcCalculateButton => 'Calcular IMC';

  @override
  String get imcResetTooltip => 'Borrar campos';

  @override
  String get imcInvalidWeightError =>
      'Peso inválido. Ingrese entre 1 y 500 kg.';

  @override
  String get imcInvalidHeightError =>
      'Altura inválida. Ingrese entre 50 y 250 cm.';

  @override
  String get imcDisclaimer =>
      'Referencia para adultos. No sustituye la evaluación de un profesional de la salud.';

  @override
  String get imcCalculationError => 'Error al calcular. Verifique los valores.';

  @override
  String get imcIdealWeightTitle => 'PESO IDEAL';

  @override
  String get imcIdealWeightRangeLabel => 'Rango saludable';

  @override
  String get imcIdealWeightStatusLabel => 'Estado';

  @override
  String get imcIdealWeightDiffLabel => 'Diferencia';

  @override
  String get imcIdealWeightOnRange => 'Dentro del ideal';

  @override
  String get imcIdealWeightAbove => 'Por encima del ideal';

  @override
  String get imcIdealWeightBelow => 'Por debajo del ideal';

  @override
  String get imcClassificationTableTitle => 'CLASIFICACIÓN DE LA OMS';

  @override
  String get imcClassificationUnderweight => 'Bajo peso';

  @override
  String get imcClassificationNormal => 'Peso normal';

  @override
  String get imcClassificationOverweight => 'Sobrepeso';

  @override
  String get imcClassificationObesityI => 'Obesidad Grado I';

  @override
  String get imcClassificationObesityII => 'Obesidad Grado II';

  @override
  String get imcClassificationObesityIII => 'Obesidad Grado III';

  @override
  String get semanticDivide => 'Dividir';

  @override
  String get semanticMultiply => 'Multiplicar';

  @override
  String get semanticSubtract => 'Restar';

  @override
  String get semanticAdd => 'Sumar';

  @override
  String get semanticBackspace => 'Borrar último dígito';

  @override
  String get semanticPercent => 'Porcentaje';

  @override
  String get semanticToggleSign => 'Cambiar signo';

  @override
  String get semanticEquals => 'Calcular resultado';

  @override
  String get semanticClear => 'Borrar todo';

  @override
  String get semanticDecimalSeparator => 'Separador decimal';

  @override
  String get semanticDisplay => 'Pantalla';

  @override
  String get adConsentDialogTitle => 'Privacidad y Anuncios';

  @override
  String get adConsentDialogBody =>
      'Esta app muestra anuncios para mantenerse gratuita. Si acepta, Unity, que proporciona los anuncios, podrá recopilar y compartir su ID de publicidad, dirección IP, ubicación aproximada, interacción con los anuncios y datos del dispositivo, de uso y de diagnóstico, para publicidad, análisis y prevención de fraudes. Si rechaza, no se muestra ningún anuncio. Puede cambiar su elección en Configuración.';

  @override
  String get privacyPolicyLabel => 'Política de privacidad';

  @override
  String get privacyPolicyUrl =>
      'https://leankar-dev.github.io/calculator-leankar-privacy/#política-de-privacidad--calculator-leankar';

  @override
  String get adConsentAccept => 'Aceptar';

  @override
  String get adConsentDecline => 'Rechazar';

  @override
  String get adLoadingPlaceholder => 'Cargando anuncio...';

  @override
  String get adUnavailable => 'Anuncio no disponible';

  @override
  String get drawerItemScientific => 'Calculadora Científica';

  @override
  String get scientificPageTitle => 'Calculadora Científica';

  @override
  String get scientificAngleModeDeg => 'DEG';

  @override
  String get scientificAngleModeRad => 'RAD';

  @override
  String get scientificShift => 'SHIFT';

  @override
  String get scientificMemoryAdd => 'Agregar a Memoria';

  @override
  String get scientificMemorySubtract => 'Restar de Memoria';

  @override
  String get scientificMemoryRecall => 'Recuperar Memoria';

  @override
  String get scientificMemoryClear => 'Borrar Memoria';

  @override
  String get scientificErrorSyntax => 'Error de sintaxis';

  @override
  String get scientificErrorParens => 'Paréntesis no balanceados';

  @override
  String get scientificErrorDomain => 'Error de dominio matemático';

  @override
  String get scientificErrorFactorialDomain =>
      'El factorial requiere un entero no negativo';

  @override
  String get scientificErrorFactorialOverflow =>
      'Valor demasiado grande para factorial';

  @override
  String get scientificErrorDivisionByZero => 'División por cero';

  @override
  String get scientificErrorOverflow => 'Resultado demasiado grande';

  @override
  String get semanticSin => 'Seno';

  @override
  String get semanticCos => 'Coseno';

  @override
  String get semanticTan => 'Tangente';

  @override
  String get semanticArcsin => 'Arcoseno';

  @override
  String get semanticArccos => 'Arcocoseno';

  @override
  String get semanticArctan => 'Arcotangente';

  @override
  String get semanticLog => 'Logaritmo base 10';

  @override
  String get semanticLn => 'Logaritmo natural';

  @override
  String get semanticExp10 => '10 elevado a x';

  @override
  String get semanticExpE => 'E elevado a x';

  @override
  String get semanticSquare => 'Al cuadrado';

  @override
  String get semanticCube => 'Al cubo';

  @override
  String get semanticPower => 'X elevado a y';

  @override
  String get semanticCubeRoot => 'Raíz cúbica';

  @override
  String get semanticSqrt => 'Raíz cuadrada';

  @override
  String get semanticReciprocal => 'Uno dividido por x';

  @override
  String get semanticAbsoluteValue => 'Valor absoluto';

  @override
  String get semanticFactorial => 'Factorial';

  @override
  String get semanticPermutation => 'Permutación';

  @override
  String get semanticPi => 'Pi';

  @override
  String get semanticEuler => 'Número de Euler';

  @override
  String get semanticOpenParen => 'Abrir paréntesis';

  @override
  String get semanticCloseParen => 'Cerrar paréntesis';

  @override
  String get semanticMemoryAdd => 'Agregar a memoria';

  @override
  String get semanticMemorySubtract => 'Restar de memoria';

  @override
  String get semanticMemoryRecall => 'Recuperar memoria';

  @override
  String get semanticMemoryClear => 'Borrar memoria';

  @override
  String get semanticAngleModeToggle => 'Alternar modo de ángulo';

  @override
  String get splashTagline => 'Calcula todo. En una sola app.';

  @override
  String get splashSemanticLabel => 'Calculator Leankar, cargando';
}
