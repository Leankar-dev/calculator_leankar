import 'package:calculator_05122025/app/app_dependencies.dart';
import 'package:calculator_05122025/app/app_scope.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/calculator/calculator_page.dart';
import 'package:calculator_05122025/presentation/settings/settings_view_model.dart';
import 'package:calculator_05122025/presentation/shared/theme/app_theme.dart';
import 'package:calculator_05122025/presentation/shared/widgets/themed_system_bars_widget.dart';
import 'package:calculator_05122025/presentation/splash/splash_page.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class AppCalculator extends StatelessWidget {
  final AppDependencies dependencies;
  final VoidCallback? onSplashReady;

  const AppCalculator({
    super.key,
    required this.dependencies,
    this.onSplashReady,
  });

  @override
  Widget build(BuildContext context) {
    final settings = dependencies.settings;
    return AppScope(
      dependencies: dependencies,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, child) => NeumorphicApp(
          debugShowCheckedModeBanner: false,
          title: AppStrings.appTitle,
          themeMode: settings.themeMode,
          locale: settings.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: SettingsViewModel.supportedLocales,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          builder: (context, child) =>
              ThemedSystemBarsWidget(child: child ?? const SizedBox.shrink()),
          home: SplashPage(
            onFirstFrame: onSplashReady,
            nextPageBuilder: (context) => const CalculatorPage(),
          ),
        ),
      ),
    );
  }
}
