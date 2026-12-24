class AppStrings {
  AppStrings._();

  static const String decimalSeparator = ',';
  static const String canonicalDecimalPoint = '.';
  static const String thousandsSeparator = '.';

  static const double maxDisplayValue = 1e15;
  static const double scientificThresholdSmall = 1e-6;
  static const double scientificThresholdLarge = 1e12;

  static const String backspaceSymbol = '\u{232B}';
  static const String percentSymbol = '\u{0025}';
  static const String toggleSignSymbol = '\u{00B1}';
  static const String additionSymbol = '\u{002B}';
  static const String subtractionSymbol = '\u{002D}';
  static const String multiplicationSymbol = '\u{00D7}';
  static const String divisionSymbol = '\u{00F7}';
  static const String clearButtonText = 'C';
  static const String equalsButtonText = '=';
  static const String initialDisplayValue = '0';

  static const String appTitle = 'Calculator App';
  static const String appName = 'Calculator Leankar';
  static const String logoAssetPath = 'assets/images/logo5.png';
  static const String homeLogoAssetPath = 'assets/images/logo6.png';
  static const String developerLogoAssetPath =
      'assets/images/logo_leankar.jpeg';
  static const String splashLogoAssetPath =
      'assets/images/logo_home_fundo_transparente.png';
  static const String settingsDeveloperName = 'Leankar.dev';
  static const String settingsEmail = 'leankar.dev@gmail.com';
  static const String settingsWebsite = 'leankar.dev';
  static const String settingsWebsiteUrl = 'https://leankar.dev';

  static const String prefThemeModeKey = 'theme_mode';
  static const String prefLocaleKey = 'locale';
  static const String prefHistoryKey = 'calculation_history';
  static const String prefScientificHistoryKey =
      'scientific_calculation_history';
  static const String prefAdConsentKey = 'ad_consent_can_request';

  static const String historyJsonExpressionKey = 'expression';
  static const String historyJsonResultKey = 'result';
  static const String historyJsonTimestampKey = 'timestamp';

  static const String themeModeSerialLight = 'light';
  static const String themeModeSerialDark = 'dark';
  static const String themeModeSerialSystem = 'system';

  static const String historyDateFormat = 'dd/MM HH:mm';

  static const String historyResultPrefix = '= ';

  static const String locale = 'pt_BR';

  static const String versionPlaceholder = '—';
  static const String versionPrefix = 'v';

  static const String imcWeightUnit = 'kg';
  static const String imcHeightUnit = 'cm';
  static const String imcUnit = 'kg/m²';
  static const String imcBelowPrefix = '< ';
  static const String imcAtLeastPrefix = '≥ ';
  static const String imcWeightHint = '70,0';
  static const String imcHeightHint = '170';
  static const String imcRangeSeparator = ' – ';

  static const String keyboardAsterisk = '*';
  static const String keyboardSlash = '/';
  static const String keyboardXLower = 'x';
  static const String keyboardXUpper = 'X';
  static const String keyboardDot = '.';
  static const String clearButtonLower = 'c';
}
