import 'package:calculator_05122025/services/logger_service.dart';
import 'package:calculator_05122025/utils/enums/calculator_key_action.dart';
import 'package:calculator_05122025/utils/keyboard/calculator_key_resolver.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

mixin CalculatorKeyboardHandlerMixin<T extends StatefulWidget> on State<T> {
  void runKeyAction(CalculatorKeyAction action, String? character);

  void runExtraKey(String? character);

  void handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;

    try {
      final action = CalculatorKeyResolver.resolve(event);
      if (action == null) {
        runExtraKey(event.character);
        return;
      }
      runKeyAction(action, event.character);
    } catch (e, stackTrace) {
      logger.error(
        'Erro ao processar evento de teclado',
        tag: '${widget.runtimeType}',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }
}
