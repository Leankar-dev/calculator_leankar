import 'package:calculator_05122025/app/app_theme.dart';
import 'package:calculator_05122025/controllers/settings_controller.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class L10nTestApp extends StatelessWidget {
  final Widget child;
  final Locale locale;
  final ThemeMode themeMode;

  const L10nTestApp({
    super.key,
    required this.child,
    this.locale = const Locale('pt', 'BR'),
    this.themeMode = ThemeMode.light,
  });

  @override
  Widget build(BuildContext context) {
    return NeumorphicApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: SettingsController.supportedLocales,
      locale: locale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: child,
    );
  }
}
