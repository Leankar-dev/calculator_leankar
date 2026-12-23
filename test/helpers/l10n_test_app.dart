import 'package:calculator_05122025/app/app_dependencies.dart';
import 'package:calculator_05122025/app/app_scope.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/settings/settings_view_model.dart';
import 'package:calculator_05122025/presentation/shared/theme/app_theme.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import 'app_dependencies_factory.dart';

class L10nTestApp extends StatefulWidget {
  final Widget child;
  final Locale locale;
  final ThemeMode themeMode;
  final AppDependencies? dependencies;

  const L10nTestApp({
    super.key,
    required this.child,
    this.locale = const Locale('pt', 'BR'),
    this.themeMode = ThemeMode.light,
    this.dependencies,
  });

  @override
  State<L10nTestApp> createState() => _L10nTestAppState();
}

class _L10nTestAppState extends State<L10nTestApp> {
  late final AppDependencies _dependencies =
      widget.dependencies ?? buildTestDependencies();

  @override
  Widget build(BuildContext context) {
    return AppScope(
      dependencies: _dependencies,
      child: NeumorphicApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: SettingsViewModel.supportedLocales,
        locale: widget.locale,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: widget.themeMode,
        home: widget.child,
      ),
    );
  }
}
