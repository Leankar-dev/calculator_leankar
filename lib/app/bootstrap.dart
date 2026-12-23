import 'dart:ui';

import 'package:calculator_05122025/app/app_calculator.dart';
import 'package:calculator_05122025/controllers/ad_consent_controller.dart';
import 'package:calculator_05122025/controllers/settings_controller.dart';
import 'package:calculator_05122025/services/logger_service.dart';
import 'package:calculator_05122025/widgets/orientation_scope_widget.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

const String _bootstrapLogTag = 'Bootstrap';

Future<void> bootstrap() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  _registerGlobalErrorHandlers();
  NeumorphicShadowRendering.useClipPath = false;

  await _loadPersistedState();

  runApp(
    const OrientationScopeWidget(
      child: AppCalculator(onSplashReady: FlutterNativeSplash.remove),
    ),
  );
}

void _registerGlobalErrorHandlers() {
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

Future<void> _loadPersistedState() async {
  try {
    await SettingsController.instance.loadSettings(
      deviceLocale: PlatformDispatcher.instance.locale,
    );
  } catch (e, stackTrace) {
    logger.error(
      'Falha ao carregar configurações, usando padrões',
      tag: _bootstrapLogTag,
      error: e,
      stackTrace: stackTrace,
    );
  }

  try {
    await AdConsentController.instance.loadPersistedConsent();
  } catch (e, stackTrace) {
    logger.error(
      'Falha ao carregar consentimento, anúncios desativados',
      tag: _bootstrapLogTag,
      error: e,
      stackTrace: stackTrace,
    );
  }
}
