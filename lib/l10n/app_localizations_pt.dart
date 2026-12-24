// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get calculatorPageTitle => 'CALCULATOR';

  @override
  String get imcPageTitle => 'Calculadora IMC';

  @override
  String get settingsPageTitle => 'Configurações';

  @override
  String get drawerItemHistory => 'Histórico';

  @override
  String get drawerItemImc => 'Calculadora IMC';

  @override
  String get drawerItemSettings => 'Configurações';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get historyClearButton => 'Limpar';

  @override
  String get historyEmptyMessage => 'Sem Histórico de cálculos';

  @override
  String get historyClearConfirmTitle => 'Limpar histórico?';

  @override
  String get historyClearConfirmBody =>
      'Todos os cálculos salvos serão apagados. Esta ação não pode ser desfeita.';

  @override
  String get snackbarValueCopied => 'Valor copiado';

  @override
  String get snackbarEmptyClipboard => 'Área de transferência vazia';

  @override
  String get snackbarInvalidPaste => 'Valor inválido para colar';

  @override
  String get snackbarAmbiguousPaste =>
      'Formato ambíguo. Use vírgula para decimais.';

  @override
  String get snackbarOutOfRange => 'Valor fora dos limites permitidos';

  @override
  String get errorDivisionByZero => 'Erro: Div/0';

  @override
  String get errorInfinity => 'Erro: Infinito';

  @override
  String get errorNan => 'Erro: Inválido';

  @override
  String get errorOverflow => 'Erro: Overflow';

  @override
  String get errorGeneric => 'Erro';

  @override
  String get settingsAppearanceSection => 'APARÊNCIA';

  @override
  String get themeOptionSystem => 'Sistema';

  @override
  String get themeOptionLight => 'Claro';

  @override
  String get themeOptionDark => 'Escuro';

  @override
  String get settingsLanguageSection => 'IDIOMA';

  @override
  String get settingsAdsSection => 'ANÚNCIOS';

  @override
  String get settingsAdsConsentTitle => 'Exibir anúncios';

  @override
  String get settingsAdsConsentDescription =>
      'Os anúncios mantêm o app gratuito. Você pode alterar esta escolha a qualquer momento.';

  @override
  String get settingsAboutSection => 'SOBRE O APP';

  @override
  String get settingsVersionLabel => 'Versão';

  @override
  String get settingsDeveloperLabel => 'Programador';

  @override
  String get settingsEmailLabel => 'E-mail';

  @override
  String get websiteOpenError => 'Não foi possível abrir o site';

  @override
  String get settingsWebsiteLabel => 'Website';

  @override
  String get imcWeightLabel => 'Peso';

  @override
  String get imcHeightLabel => 'Altura';

  @override
  String get imcCalculateButton => 'Calcular IMC';

  @override
  String get imcResetTooltip => 'Limpar campos';

  @override
  String get imcInvalidWeightError =>
      'Peso inválido. Informe entre 1 e 500 kg.';

  @override
  String get imcInvalidHeightError =>
      'Altura inválida. Informe entre 50 e 250 cm.';

  @override
  String get imcDisclaimer =>
      'Referência para adultos. Não substitui avaliação de um profissional de saúde.';

  @override
  String get imcCalculationError => 'Erro ao calcular. Verifique os valores.';

  @override
  String get imcIdealWeightTitle => 'PESO IDEAL';

  @override
  String get imcIdealWeightRangeLabel => 'Faixa saudável';

  @override
  String get imcIdealWeightStatusLabel => 'Situação';

  @override
  String get imcIdealWeightDiffLabel => 'Diferença';

  @override
  String get imcIdealWeightOnRange => 'Dentro do ideal';

  @override
  String get imcIdealWeightAbove => 'Acima do ideal';

  @override
  String get imcIdealWeightBelow => 'Abaixo do ideal';

  @override
  String get imcClassificationTableTitle => 'CLASSIFICAÇÃO DA OMS';

  @override
  String get imcClassificationUnderweight => 'Abaixo do peso';

  @override
  String get imcClassificationNormal => 'Peso normal';

  @override
  String get imcClassificationOverweight => 'Sobrepeso';

  @override
  String get imcClassificationObesityI => 'Obesidade Grau I';

  @override
  String get imcClassificationObesityII => 'Obesidade Grau II';

  @override
  String get imcClassificationObesityIII => 'Obesidade Grau III';

  @override
  String get semanticDivide => 'Dividir';

  @override
  String get semanticMultiply => 'Multiplicar';

  @override
  String get semanticSubtract => 'Subtrair';

  @override
  String get semanticAdd => 'Adicionar';

  @override
  String get semanticBackspace => 'Apagar último dígito';

  @override
  String get semanticPercent => 'Porcentagem';

  @override
  String get semanticToggleSign => 'Alternar sinal';

  @override
  String get semanticEquals => 'Calcular resultado';

  @override
  String get semanticClear => 'Limpar tudo';

  @override
  String get semanticDecimalSeparator => 'Vírgula decimal';

  @override
  String get semanticDisplay => 'Visor';

  @override
  String get adConsentDialogTitle => 'Privacidade e Anúncios';

  @override
  String get adConsentDialogBody =>
      'Este app exibe anúncios para se manter gratuito. Se você aceitar, a Unity, que fornece os anúncios, poderá coletar e compartilhar seu ID de publicidade, endereço IP, localização aproximada, interação com os anúncios e dados do aparelho, de uso e de diagnóstico, para publicidade, análise e prevenção de fraudes. Se recusar, nenhum anúncio aparece. Você pode mudar a escolha em Configurações.';

  @override
  String get privacyPolicyLabel => 'Política de privacidade';

  @override
  String get privacyPolicyUrl =>
      'https://leankar-dev.github.io/calculator-leankar-privacy/#política-de-privacidade--calculator-leankar';

  @override
  String get adConsentAccept => 'Aceitar';

  @override
  String get adConsentDecline => 'Recusar';

  @override
  String get adLoadingPlaceholder => 'Carregando anúncio...';

  @override
  String get adUnavailable => 'Anúncio indisponível';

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
  String get scientificMemoryAdd => 'Adicionar à Memória';

  @override
  String get scientificMemorySubtract => 'Subtrair da Memória';

  @override
  String get scientificMemoryRecall => 'Recuperar da Memória';

  @override
  String get scientificMemoryClear => 'Limpar Memória';

  @override
  String get scientificErrorSyntax => 'Erro de sintaxe';

  @override
  String get scientificErrorParens => 'Parênteses não fechados';

  @override
  String get scientificErrorDomain => 'Erro de domínio matemático';

  @override
  String get scientificErrorFactorialDomain =>
      'Fatorial requer inteiro não-negativo';

  @override
  String get scientificErrorFactorialOverflow =>
      'Valor grande demais para fatorial';

  @override
  String get scientificErrorDivisionByZero => 'Divisão por zero';

  @override
  String get scientificErrorOverflow => 'Resultado grande demais';

  @override
  String get semanticSin => 'Seno';

  @override
  String get semanticCos => 'Cosseno';

  @override
  String get semanticTan => 'Tangente';

  @override
  String get semanticArcsin => 'Arco seno';

  @override
  String get semanticArccos => 'Arco cosseno';

  @override
  String get semanticArctan => 'Arco tangente';

  @override
  String get semanticLog => 'Logaritmo base 10';

  @override
  String get semanticLn => 'Logaritmo natural';

  @override
  String get semanticExp10 => '10 elevado a x';

  @override
  String get semanticExpE => 'E elevado a x';

  @override
  String get semanticSquare => 'Ao quadrado';

  @override
  String get semanticCube => 'Ao cubo';

  @override
  String get semanticPower => 'X elevado a y';

  @override
  String get semanticCubeRoot => 'Raiz cúbica';

  @override
  String get semanticSqrt => 'Raiz quadrada';

  @override
  String get semanticReciprocal => 'Um dividido por x';

  @override
  String get semanticAbsoluteValue => 'Valor absoluto';

  @override
  String get semanticFactorial => 'Fatorial';

  @override
  String get semanticPermutation => 'Permutação';

  @override
  String get semanticPi => 'Pi';

  @override
  String get semanticEuler => 'Número de Euler';

  @override
  String get semanticOpenParen => 'Abrir parêntese';

  @override
  String get semanticCloseParen => 'Fechar parêntese';

  @override
  String get semanticMemoryAdd => 'Adicionar à memória';

  @override
  String get semanticMemorySubtract => 'Subtrair da memória';

  @override
  String get semanticMemoryRecall => 'Recuperar da memória';

  @override
  String get semanticMemoryClear => 'Limpar memória';

  @override
  String get semanticAngleModeToggle => 'Alternar modo de ângulo';

  @override
  String get splashTagline => 'Calcule tudo. Em um só app.';

  @override
  String get splashSemanticLabel => 'Calculator Leankar, carregando';
}

/// The translations for Portuguese, as used in Brazil (`pt_BR`).
class AppLocalizationsPtBr extends AppLocalizationsPt {
  AppLocalizationsPtBr() : super('pt_BR');

  @override
  String get calculatorPageTitle => 'CALCULATOR';

  @override
  String get imcPageTitle => 'Calculadora IMC';

  @override
  String get settingsPageTitle => 'Configurações';

  @override
  String get drawerItemHistory => 'Histórico';

  @override
  String get drawerItemImc => 'Calculadora IMC';

  @override
  String get drawerItemSettings => 'Configurações';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get historyClearButton => 'Limpar';

  @override
  String get historyEmptyMessage => 'Sem Histórico de cálculos';

  @override
  String get historyClearConfirmTitle => 'Limpar histórico?';

  @override
  String get historyClearConfirmBody =>
      'Todos os cálculos salvos serão apagados. Esta ação não pode ser desfeita.';

  @override
  String get snackbarValueCopied => 'Valor copiado';

  @override
  String get snackbarEmptyClipboard => 'Área de transferência vazia';

  @override
  String get snackbarInvalidPaste => 'Valor inválido para colar';

  @override
  String get snackbarAmbiguousPaste =>
      'Formato ambíguo. Use vírgula para decimais.';

  @override
  String get snackbarOutOfRange => 'Valor fora dos limites permitidos';

  @override
  String get errorDivisionByZero => 'Erro: Div/0';

  @override
  String get errorInfinity => 'Erro: Infinito';

  @override
  String get errorNan => 'Erro: Inválido';

  @override
  String get errorOverflow => 'Erro: Overflow';

  @override
  String get errorGeneric => 'Erro';

  @override
  String get settingsAppearanceSection => 'APARÊNCIA';

  @override
  String get themeOptionSystem => 'Sistema';

  @override
  String get themeOptionLight => 'Claro';

  @override
  String get themeOptionDark => 'Escuro';

  @override
  String get settingsLanguageSection => 'IDIOMA';

  @override
  String get settingsAdsSection => 'ANÚNCIOS';

  @override
  String get settingsAdsConsentTitle => 'Exibir anúncios';

  @override
  String get settingsAdsConsentDescription =>
      'Os anúncios mantêm o app gratuito. Você pode alterar esta escolha a qualquer momento.';

  @override
  String get settingsAboutSection => 'SOBRE O APP';

  @override
  String get settingsVersionLabel => 'Versão';

  @override
  String get settingsDeveloperLabel => 'Programador';

  @override
  String get settingsEmailLabel => 'E-mail';

  @override
  String get websiteOpenError => 'Não foi possível abrir o site';

  @override
  String get settingsWebsiteLabel => 'Website';

  @override
  String get imcWeightLabel => 'Peso';

  @override
  String get imcHeightLabel => 'Altura';

  @override
  String get imcCalculateButton => 'Calcular IMC';

  @override
  String get imcResetTooltip => 'Limpar campos';

  @override
  String get imcInvalidWeightError =>
      'Peso inválido. Informe entre 1 e 500 kg.';

  @override
  String get imcInvalidHeightError =>
      'Altura inválida. Informe entre 50 e 250 cm.';

  @override
  String get imcDisclaimer =>
      'Referência para adultos. Não substitui avaliação de um profissional de saúde.';

  @override
  String get imcCalculationError => 'Erro ao calcular. Verifique os valores.';

  @override
  String get imcIdealWeightTitle => 'PESO IDEAL';

  @override
  String get imcIdealWeightRangeLabel => 'Faixa saudável';

  @override
  String get imcIdealWeightStatusLabel => 'Situação';

  @override
  String get imcIdealWeightDiffLabel => 'Diferença';

  @override
  String get imcIdealWeightOnRange => 'Dentro do ideal';

  @override
  String get imcIdealWeightAbove => 'Acima do ideal';

  @override
  String get imcIdealWeightBelow => 'Abaixo do ideal';

  @override
  String get imcClassificationTableTitle => 'CLASSIFICAÇÃO DA OMS';

  @override
  String get imcClassificationUnderweight => 'Abaixo do peso';

  @override
  String get imcClassificationNormal => 'Peso normal';

  @override
  String get imcClassificationOverweight => 'Sobrepeso';

  @override
  String get imcClassificationObesityI => 'Obesidade Grau I';

  @override
  String get imcClassificationObesityII => 'Obesidade Grau II';

  @override
  String get imcClassificationObesityIII => 'Obesidade Grau III';

  @override
  String get semanticDivide => 'Dividir';

  @override
  String get semanticMultiply => 'Multiplicar';

  @override
  String get semanticSubtract => 'Subtrair';

  @override
  String get semanticAdd => 'Adicionar';

  @override
  String get semanticBackspace => 'Apagar último dígito';

  @override
  String get semanticPercent => 'Porcentagem';

  @override
  String get semanticToggleSign => 'Alternar sinal';

  @override
  String get semanticEquals => 'Calcular resultado';

  @override
  String get semanticClear => 'Limpar tudo';

  @override
  String get semanticDecimalSeparator => 'Vírgula decimal';

  @override
  String get semanticDisplay => 'Visor';

  @override
  String get adConsentDialogTitle => 'Privacidade e Anúncios';

  @override
  String get adConsentDialogBody =>
      'Este app exibe anúncios para se manter gratuito. Se você aceitar, a Unity, que fornece os anúncios, poderá coletar e compartilhar seu ID de publicidade, endereço IP, localização aproximada, interação com os anúncios e dados do aparelho, de uso e de diagnóstico, para publicidade, análise e prevenção de fraudes. Se recusar, nenhum anúncio aparece. Você pode mudar a escolha em Configurações.';

  @override
  String get privacyPolicyLabel => 'Política de privacidade';

  @override
  String get privacyPolicyUrl =>
      'https://leankar-dev.github.io/calculator-leankar-privacy/#política-de-privacidade--calculator-leankar';

  @override
  String get adConsentAccept => 'Aceitar';

  @override
  String get adConsentDecline => 'Recusar';

  @override
  String get adLoadingPlaceholder => 'Carregando anúncio...';

  @override
  String get adUnavailable => 'Anúncio indisponível';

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
  String get scientificMemoryAdd => 'Adicionar à Memória';

  @override
  String get scientificMemorySubtract => 'Subtrair da Memória';

  @override
  String get scientificMemoryRecall => 'Recuperar da Memória';

  @override
  String get scientificMemoryClear => 'Limpar Memória';

  @override
  String get scientificErrorSyntax => 'Erro de sintaxe';

  @override
  String get scientificErrorParens => 'Parênteses não fechados';

  @override
  String get scientificErrorDomain => 'Erro de domínio matemático';

  @override
  String get scientificErrorFactorialDomain =>
      'Fatorial requer inteiro não-negativo';

  @override
  String get scientificErrorFactorialOverflow =>
      'Valor grande demais para fatorial';

  @override
  String get scientificErrorDivisionByZero => 'Divisão por zero';

  @override
  String get scientificErrorOverflow => 'Resultado grande demais';

  @override
  String get semanticSin => 'Seno';

  @override
  String get semanticCos => 'Cosseno';

  @override
  String get semanticTan => 'Tangente';

  @override
  String get semanticArcsin => 'Arco seno';

  @override
  String get semanticArccos => 'Arco cosseno';

  @override
  String get semanticArctan => 'Arco tangente';

  @override
  String get semanticLog => 'Logaritmo base 10';

  @override
  String get semanticLn => 'Logaritmo natural';

  @override
  String get semanticExp10 => '10 elevado a x';

  @override
  String get semanticExpE => 'E elevado a x';

  @override
  String get semanticSquare => 'Ao quadrado';

  @override
  String get semanticCube => 'Ao cubo';

  @override
  String get semanticPower => 'X elevado a y';

  @override
  String get semanticCubeRoot => 'Raiz cúbica';

  @override
  String get semanticSqrt => 'Raiz quadrada';

  @override
  String get semanticReciprocal => 'Um dividido por x';

  @override
  String get semanticAbsoluteValue => 'Valor absoluto';

  @override
  String get semanticFactorial => 'Fatorial';

  @override
  String get semanticPermutation => 'Permutação';

  @override
  String get semanticPi => 'Pi';

  @override
  String get semanticEuler => 'Número de Euler';

  @override
  String get semanticOpenParen => 'Abrir parêntese';

  @override
  String get semanticCloseParen => 'Fechar parêntese';

  @override
  String get semanticMemoryAdd => 'Adicionar à memória';

  @override
  String get semanticMemorySubtract => 'Subtrair da memória';

  @override
  String get semanticMemoryRecall => 'Recuperar da memória';

  @override
  String get semanticMemoryClear => 'Limpar memória';

  @override
  String get semanticAngleModeToggle => 'Alternar modo de ângulo';

  @override
  String get splashTagline => 'Calcule tudo. Em um só app.';

  @override
  String get splashSemanticLabel => 'Calculator Leankar, carregando';
}
