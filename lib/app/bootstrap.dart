import 'dart:ui';

import 'package:calculator_05122025/app/app_calculator.dart';
import 'package:calculator_05122025/app/app_composition.dart';
import 'package:calculator_05122025/app/app_dependencies.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/presentation/shared/widgets/orientation_scope_widget.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

const String _bootstrapLogTag = 'Bootstrap';

Future<void> bootstrap() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  final dependencies = AppComposition.create();
  _registerGlobalErrorHandlers(dependencies.logger);
  NeumorphicShadowRendering.useClipPath = false;

  await _loadPersistedState(dependencies);

  runApp(
    OrientationScopeWidget(
      child: AppCalculator(
        dependencies: dependencies,
        onSplashReady: FlutterNativeSplash.remove,
      ),
    ),
  );
}

void _registerGlobalErrorHandlers(AppLogger logger) {
  FlutterError.onError = (details) {
    logger.error(
      'Erro do framework',
      tag: _bootstrapLogTag,
      error: details.exception,
      stackTrace: details.stack,
    );
    FlutterError.presentError(details);
  };

  PlatformDispatcher.instance.onError = (error, stackTrace) {
    logger.error(
      'Erro não tratado',
      tag: _bootstrapLogTag,
      error: error,
      stackTrace: stackTrace,
    );
    return true;
  };
}

Future<void> _loadPersistedState(AppDependencies dependencies) async {
  try {
    await dependencies.settings.loadSettings(
      deviceLocale: PlatformDispatcher.instance.locale,
    );
  } catch (e, stackTrace) {
    dependencies.logger.error(
      'Falha ao carregar configurações, usando padrões',
      tag: _bootstrapLogTag,
      error: e,
      stackTrace: stackTrace,
    );
  }

  try {
    await dependencies.adConsent.loadPersistedConsent();
  } catch (e, stackTrace) {
    dependencies.logger.error(
      'Falha ao carregar consentimento, anúncios desativados',
      tag: _bootstrapLogTag,
      error: e,
      stackTrace: stackTrace,
    );
  }
}
