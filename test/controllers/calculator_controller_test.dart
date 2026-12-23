import 'dart:async';

import 'package:calculator_05122025/controllers/calculator_controller.dart';
import 'package:calculator_05122025/models/calculation_history.dart';
import 'package:calculator_05122025/utils/constants/app_sizes.dart';
import 'package:calculator_05122025/utils/enums/error_type.dart';
import 'package:calculator_05122025/utils/enums/operations_type.dart';
import 'package:calculator_05122025/utils/enums/paste_result.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../mocks/mock_error_handler.dart';
import '../mocks/mock_logger_service.dart';
import '../mocks/mock_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CalculatorController controller;
  late MockStorageService mockStorageService;
  late MockErrorHandler mockErrorHandler;
  late MockLoggerService mockLoggerService;

  setUp(() {
    mockStorageService = MockStorageService();
    mockErrorHandler = MockErrorHandler();
    mockLoggerService = MockLoggerService();
    controller = CalculatorController(
      storageService: mockStorageService,
      errorHandler: mockErrorHandler,
      logger: mockLoggerService,
    );
  });

  group('CalculatorController', () {
    group('Estado inicial', () {
      test('displayText deve ser "0" inicialmente', () {
        expect(controller.displayText, '0');
      });

      test('expressionDisplay deve ser vazio inicialmente', () {
        expect(controller.expressionDisplay, '');
      });
    });

    group('appendNumber', () {
      test('deve substituir 0 por número digitado', () {
        controller.appendNumber('5');
        expect(controller.displayText, '5');
      });

      test('deve concatenar números', () {
        controller.appendNumber('1');
        controller.appendNumber('2');
        controller.appendNumber('3');
        expect(controller.displayText, '123');
      });

      test('deve permitir múltiplos zeros após outro número', () {
        controller.appendNumber('1');
        controller.appendNumber('0');
        controller.appendNumber('0');
        expect(controller.displayText, '100');
      });
    });

    group('appendDecimal', () {
      test('deve adicionar vírgula ao número', () {
        controller.appendNumber('5');
        controller.appendDecimal();
        expect(controller.displayText, '5,');
      });

      test('não deve adicionar vírgula duplicada', () {
        controller.appendNumber('5');
        controller.appendDecimal();
        controller.appendDecimal();
        expect(controller.displayText, '5,');
      });

      test('deve adicionar "0," quando display está em 0', () {
        controller.appendDecimal();
        expect(controller.displayText, '0,');
      });
    });

    group('clearDisplay', () {
      test('deve resetar para estado inicial', () {
        controller.appendNumber('1');
        controller.appendNumber('2');
        controller.appendNumber('3');
        controller.clearDisplay();
        expect(controller.displayText, '0');
        expect(controller.expressionDisplay, '');
      });
    });

    group('backspace', () {
      test('deve remover último dígito', () {
        controller.appendNumber('1');
        controller.appendNumber('2');
        controller.appendNumber('3');
        controller.backspace();
        expect(controller.displayText, '12');
      });

      test('deve mostrar 0 quando apenas um dígito resta', () {
        controller.appendNumber('5');
        controller.backspace();
        expect(controller.displayText, '0');
      });
    });

    group('Operações aritméticas', () {
      test('deve realizar adição corretamente', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.addition);
        controller.appendNumber('3');
        controller.calculateResult();
        expect(controller.displayText, '8');
      });

      test('deve realizar subtração corretamente', () {
        controller.appendNumber('1');
        controller.appendNumber('0');
        controller.setOperationType(OperationsType.subtraction);
        controller.appendNumber('4');
        controller.calculateResult();
        expect(controller.displayText, '6');
      });

      test('deve realizar multiplicação corretamente', () {
        controller.appendNumber('6');
        controller.setOperationType(OperationsType.multiplication);
        controller.appendNumber('7');
        controller.calculateResult();
        expect(controller.displayText, '42');
      });

      test('deve realizar divisão corretamente', () {
        controller.appendNumber('2');
        controller.appendNumber('0');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('4');
        controller.calculateResult();
        expect(controller.displayText, '5');
      });

      test('deve mostrar erro na divisão por zero', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('0');
        controller.calculateResult();
        expect(controller.hasError, isTrue);
        expect(controller.state.errorType, ErrorType.divisionByZero);
      });

      test('deve mostrar expressão durante operação', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.addition);
        expect(controller.expressionDisplay, '5 +');
      });
    });

    group('calculatePercentage', () {
      test('deve calcular porcentagem simples', () {
        controller.appendNumber('5');
        controller.appendNumber('0');
        controller.calculatePercentage();
        expect(controller.displayText, '0,5');
      });

      test('deve calcular porcentagem em operação', () {
        controller.appendNumber('2');
        controller.appendNumber('0');
        controller.appendNumber('0');
        controller.setOperationType(OperationsType.addition);
        controller.appendNumber('1');
        controller.appendNumber('0');
        controller.calculatePercentage();
        expect(controller.displayText, '20');
      });
    });

    group('Operações encadeadas', () {
      test('deve realizar operações em sequência', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.addition);
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.multiplication);
        expect(controller.displayText, '10');
        controller.appendNumber('2');
        controller.calculateResult();
        expect(controller.displayText, '20');
      });
    });

    group('Números decimais', () {
      test('deve operar com números decimais', () {
        controller.appendNumber('2');
        controller.appendDecimal();
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.multiplication);
        controller.appendNumber('4');
        controller.calculateResult();
        expect(controller.displayText, '10');
      });

      test('deve formatar resultado decimal corretamente', () {
        controller.appendNumber('1');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('4');
        controller.calculateResult();
        expect(controller.displayText, '0,25');
      });
    });

    group('Notificações', () {
      test('deve notificar listeners ao mudar estado', () {
        int notifyCount = 0;
        controller.addListener(() => notifyCount++);

        controller.appendNumber('5');
        expect(notifyCount, 1);

        controller.setOperationType(OperationsType.addition);
        expect(notifyCount, 2);

        controller.appendNumber('3');
        expect(notifyCount, 3);

        controller.calculateResult();
        expect(notifyCount, 4);
      });

      test(
        'deve notificar listeners ao entrar em erro por operador encadeado',
        () {
          controller.appendNumber('5');
          controller.setOperationType(OperationsType.division);
          controller.appendNumber('0');

          int notifyCount = 0;
          controller.addListener(() => notifyCount++);
          controller.setOperationType(OperationsType.addition);

          expect(controller.hasError, isTrue);
          expect(notifyCount, greaterThan(0));
        },
      );

      test(
        'deve notificar listeners ao entrar em erro por overflow em porcentagem',
        () {
          controller.appendNumber('9');
          for (int i = 0; i < 14; i++) {
            controller.appendNumber('9');
          }
          controller.setOperationType(OperationsType.addition);
          controller.appendNumber('9');
          for (int i = 0; i < 14; i++) {
            controller.appendNumber('9');
          }

          int notifyCount = 0;
          controller.addListener(() => notifyCount++);
          controller.calculatePercentage();

          expect(controller.hasError, isTrue);
          expect(notifyCount, greaterThan(0));
        },
      );
    });

    group('Limites de entrada', () {
      test('deve limitar número de dígitos (máximo 15)', () {
        for (int i = 0; i < 20; i++) {
          controller.appendNumber('9');
        }
        final digitsOnly = controller.displayText.replaceAll('.', '');
        expect(digitsOnly.length, lessThanOrEqualTo(15));
      });

      test('deve limitar casas decimais', () {
        controller.appendNumber('1');
        controller.appendDecimal();
        for (int i = 0; i < 15; i++) {
          controller.appendNumber('3');
        }
        final parts = controller.displayText.split(',');
        expect(parts.length, 2);
        final totalDigits =
            parts[0].replaceAll('.', '').length + parts[1].length;
        expect(totalDigits, lessThanOrEqualTo(15));
      });

      test('não deve permitir múltiplos zeros no início', () {
        controller.appendNumber('0');
        controller.appendNumber('0');
        controller.appendNumber('0');
        expect(controller.displayText, '0');
      });

      test('deve permitir zero após vírgula', () {
        controller.appendDecimal();
        controller.appendNumber('0');
        controller.appendNumber('0');
        controller.appendNumber('5');
        expect(controller.displayText, '0,005');
      });
    });

    group('Comportamento após erro', () {
      test('deve limpar erro ao digitar novo número', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('0');
        controller.calculateResult();
        expect(controller.hasError, isTrue);

        controller.appendNumber('7');
        expect(controller.displayText, '7');
      });

      test('deve limpar erro ao adicionar decimal', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('0');
        controller.calculateResult();
        expect(controller.hasError, isTrue);

        controller.appendDecimal();
        expect(controller.displayText, '0,');
      });

      test('deve limpar erro ao definir operação', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('0');
        controller.calculateResult();
        expect(controller.hasError, isTrue);

        controller.setOperationType(OperationsType.addition);
        expect(controller.displayText, '0');
        expect(controller.expressionDisplay, '0 +');
      });

      test('deve limpar erro ao pressionar backspace', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('0');
        controller.calculateResult();
        expect(controller.hasError, isTrue);

        controller.backspace();
        expect(controller.displayText, '0');
        expect(controller.expressionDisplay, '');
      });

      test('não deve calcular porcentagem em estado de erro', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('0');
        controller.calculateResult();
        expect(controller.hasError, isTrue);

        controller.calculatePercentage();
        expect(controller.hasError, isTrue);
      });
    });

    group('Casos especiais de operação', () {
      test('não deve fazer nada ao pressionar = sem operação pendente', () {
        controller.appendNumber('5');
        controller.calculateResult();
        expect(controller.displayText, '5');
      });

      test('deve manter resultado ao pressionar = múltiplas vezes', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.addition);
        controller.appendNumber('3');
        controller.calculateResult();
        expect(controller.displayText, '8');

        controller.calculateResult();
        expect(controller.displayText, '8');
      });

      test('deve permitir mudar operador antes de digitar segundo número', () {
        controller.appendNumber('1');
        controller.appendNumber('0');
        controller.setOperationType(OperationsType.addition);
        expect(controller.expressionDisplay, '10 +');

        controller.setOperationType(OperationsType.subtraction);
        expect(controller.expressionDisplay, '10 -');

        controller.appendNumber('3');
        controller.calculateResult();
        expect(controller.displayText, '7');
      });

      test('deve calcular 0 dividido por número', () {
        controller.appendNumber('0');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('5');
        controller.calculateResult();
        expect(controller.displayText, '0');
      });

      test('deve calcular resultado negativo', () {
        controller.appendNumber('3');
        controller.setOperationType(OperationsType.subtraction);
        controller.appendNumber('1');
        controller.appendNumber('0');
        controller.calculateResult();
        expect(controller.displayText, '-7');
      });

      test('deve multiplicar por zero', () {
        controller.appendNumber('9');
        controller.appendNumber('9');
        controller.appendNumber('9');
        controller.setOperationType(OperationsType.multiplication);
        controller.appendNumber('0');
        controller.calculateResult();
        expect(controller.displayText, '0');
      });

      test('deve calcular operação encadeada que resulta em erro', () {
        controller.appendNumber('1');
        controller.setOperationType(OperationsType.subtraction);
        controller.appendNumber('1');
        controller.setOperationType(OperationsType.division);
        controller.clearDisplay();
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.addition);
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.division);
        expect(controller.displayText, '10');
        controller.appendNumber('0');
        controller.calculateResult();
        expect(controller.hasError, isTrue);
      });
    });

    group('Casos de borda de entrada', () {
      test('backspace quando display já é 0 deve manter 0', () {
        expect(controller.displayText, '0');
        controller.backspace();
        expect(controller.displayText, '0');
      });

      test('múltiplos backspaces devem parar em 0', () {
        controller.appendNumber('1');
        controller.appendNumber('2');
        controller.backspace();
        controller.backspace();
        controller.backspace();
        controller.backspace();
        expect(controller.displayText, '0');
      });

      test('backspace deve remover vírgula', () {
        controller.appendNumber('5');
        controller.appendDecimal();
        expect(controller.displayText, '5,');
        controller.backspace();
        expect(controller.displayText, '5');
      });

      test('deve iniciar com 0, antes de vírgula quando display é 0', () {
        controller.appendDecimal();
        expect(controller.displayText, '0,');
      });

      test('deve resetar display ao digitar número após resultado', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.addition);
        controller.appendNumber('3');
        controller.calculateResult();
        expect(controller.displayText, '8');

        controller.appendNumber('2');
        expect(controller.displayText, '2');
      });

      test('deve continuar operação com resultado anterior', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.addition);
        controller.appendNumber('3');
        controller.calculateResult();
        expect(controller.displayText, '8');

        controller.setOperationType(OperationsType.multiplication);
        controller.appendNumber('2');
        controller.calculateResult();
        expect(controller.displayText, '16');
      });
    });

    group('Histórico', () {
      group('carregamento em andamento', () {
        CalculationHistory savedEntry(String expression) => CalculationHistory(
          expression: expression,
          result: '1',
          timestamp: DateTime.utc(2026),
        );

        Future<List<String>> persistedExpressions() async {
          final persisted = await mockStorageService.loadHistory();
          return persisted.value.map((entry) => entry.expression).toList();
        }

        List<String> visibleExpressions() =>
            controller.history.map((entry) => entry.expression).toList();

        Future<void> calculateOnePlusTwo() async {
          controller.appendNumber('1');
          controller.setOperationType(OperationsType.addition);
          controller.appendNumber('2');
          await controller.calculateResult();
        }

        late Completer<void> loadGate;

        setUp(() async {
          await mockStorageService.saveHistory([
            savedEntry('recente'),
            savedEntry('antiga'),
          ]);
          loadGate = Completer<void>();
          mockStorageService.loadGate = loadGate;
        });

        test(
          'cálculo feito antes de terminar fica à frente e é salvo',
          () async {
            final loading = controller.loadHistory();
            await calculateOnePlusTwo();
            loadGate.complete();
            await loading;

            expect(visibleExpressions(), ['1 + 2', 'recente', 'antiga']);
            expect(await persistedExpressions(), [
              '1 + 2',
              'recente',
              'antiga',
            ]);
          },
        );

        test('a mescla respeita o limite de itens', () async {
          await mockStorageService.saveHistory([
            for (var index = 0; index < AppSizes.maxHistoryItems; index++)
              savedEntry('item $index'),
          ]);

          final loading = controller.loadHistory();
          await calculateOnePlusTwo();
          loadGate.complete();
          await loading;

          expect(controller.history, hasLength(AppSizes.maxHistoryItems));
          expect(visibleExpressions().first, '1 + 2');
        });

        test('limpar antes de terminar não traz os itens de volta', () async {
          final loading = controller.loadHistory();
          await controller.clearHistory();
          await mockStorageService.saveHistory([savedEntry('lida')]);
          loadGate.complete();
          await loading;

          expect(controller.history, isEmpty);
        });

        test('falha ao carregar preserva o cálculo novo', () async {
          final loading = controller.loadHistory();
          await calculateOnePlusTwo();
          mockStorageService.shouldFail = true;
          loadGate.complete();
          await loading;

          expect(visibleExpressions(), ['1 + 2']);
        });

        test('recarregar não duplica itens', () async {
          loadGate.complete();
          await controller.loadHistory();
          await calculateOnePlusTwo();
          await controller.loadHistory();

          expect(visibleExpressions(), ['1 + 2', 'recente', 'antiga']);
        });

        test('sair da tela antes de terminar salva sem notificar', () async {
          final disposedController = CalculatorController(
            storageService: mockStorageService,
            errorHandler: mockErrorHandler,
            logger: mockLoggerService,
          );
          controller = disposedController;
          final loading = disposedController.loadHistory();
          await calculateOnePlusTwo();
          disposedController.dispose();
          controller = CalculatorController(
            storageService: mockStorageService,
            errorHandler: mockErrorHandler,
            logger: mockLoggerService,
          );
          loadGate.complete();

          await expectLater(loading, completes);
          expect(await persistedExpressions(), ['1 + 2', 'recente', 'antiga']);
        });
      });

      test('deve carregar histórico vazio inicialmente', () async {
        await controller.loadHistory();
        expect(controller.history, isEmpty);
        expect(controller.isLoading, false);
        expect(controller.hasError, false);
      });

      test('deve adicionar cálculo ao histórico', () async {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.addition);
        controller.appendNumber('3');
        controller.calculateResult();

        await Future.delayed(const Duration(milliseconds: 100));

        expect(controller.history, hasLength(1));
        expect(controller.history.first.expression, '5 + 3');
        expect(controller.history.first.result, '8');
      });

      test('deve limpar histórico', () async {
        controller.appendNumber('2');
        controller.setOperationType(OperationsType.multiplication);
        controller.appendNumber('3');
        controller.calculateResult();

        await Future.delayed(const Duration(milliseconds: 100));
        expect(controller.history, hasLength(1));

        await controller.clearHistory();
        expect(controller.history, isEmpty);
      });

      test('deve usar resultado do histórico', () async {
        controller.appendNumber('1');
        controller.appendNumber('0');
        controller.setOperationType(OperationsType.addition);
        controller.appendNumber('5');
        controller.calculateResult();

        await Future.delayed(const Duration(milliseconds: 100));
        expect(controller.history, hasLength(1));

        controller.clearDisplay();
        controller.useHistoryResult(controller.history.first);

        expect(controller.displayText, '15');
        expect(controller.expressionDisplay, '');
      });

      test('deve normalizar resultado em notação científica do histórico', () {
        final item = CalculationHistory(
          expression: '234500 × 1',
          result: '2,345e5',
          timestamp: DateTime.now().toUtc(),
        );
        controller.useHistoryResult(item);
        expect(controller.displayText, '234.500');
        expect(controller.hasError, false);
        expect(controller.expressionDisplay, '');
      });

      test('deve limpar estado de erro ao usar resultado do histórico', () {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('0');
        controller.calculateResult();
        expect(controller.hasError, true);

        final item = CalculationHistory(
          expression: '10 + 5',
          result: '15',
          timestamp: DateTime.now().toUtc(),
        );
        controller.useHistoryResult(item);

        expect(controller.displayText, '15');
        expect(controller.hasError, false);
      });

      test(
        'deve tratar erro ao carregar histórico sem colocar a calculadora em estado de erro',
        () async {
          mockStorageService.shouldFail = true;
          await controller.loadHistory();

          expect(controller.history, isEmpty);
          expect(controller.hasError, false);
          expect(controller.isLoading, false);
        },
      );

      test(
        'deve continuar calculando normalmente após falha ao carregar histórico',
        () async {
          mockStorageService.shouldFail = true;
          await controller.loadHistory();

          controller.appendNumber('2');
          controller.setOperationType(OperationsType.addition);
          controller.appendNumber('3');
          await controller.calculateResult();

          expect(controller.displayText, '5');
        },
      );

      test('não deve adicionar erro ao histórico', () async {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('0');
        controller.calculateResult();

        await Future.delayed(const Duration(milliseconds: 100));

        expect(controller.history, isEmpty);
      });

      test('deve limitar histórico a maxHistoryItems itens', () async {
        for (int i = 0; i < AppSizes.maxHistoryItems + 5; i++) {
          controller.appendNumber('1');
          controller.setOperationType(OperationsType.addition);
          controller.appendNumber('1');
          await controller.calculateResult();
        }

        expect(controller.history.length, AppSizes.maxHistoryItems);
      });

      test(
        'deve remover o item mais antigo quando limite é excedido',
        () async {
          controller.appendNumber('1');
          controller.setOperationType(OperationsType.addition);
          controller.appendNumber('1');
          await controller.calculateResult();

          final firstExpression = controller.history.last.expression;

          for (int i = 0; i < AppSizes.maxHistoryItems; i++) {
            controller.appendNumber('2');
            controller.setOperationType(OperationsType.addition);
            controller.appendNumber('2');
            await controller.calculateResult();
          }

          expect(controller.history.length, AppSizes.maxHistoryItems);
          expect(
            controller.history.any((h) => h.expression == firstExpression),
            false,
          );
        },
      );
    });

    group('Overflow e validação', () {
      test('deve mostrar erro de overflow para números muito grandes', () {
        controller.appendNumber('1');
        for (int i = 0; i < 14; i++) {
          controller.appendNumber('0');
        }
        controller.setOperationType(OperationsType.multiplication);
        controller.appendNumber('1');
        controller.appendNumber('0');
        controller.appendNumber('0');
        controller.calculateResult();

        expect(controller.hasError, isTrue);
      });

      test('deve usar notação científica para números grandes permitidos', () {
        controller.appendNumber('1');
        for (int i = 0; i < 12; i++) {
          controller.appendNumber('0');
        }
        controller.setOperationType(OperationsType.multiplication);
        controller.appendNumber('1');
        controller.calculateResult();

        expect(controller.displayText.contains('e'), isTrue);
      });
    });

    group('Edge cases de porcentagem', () {
      test('porcentagem de 0 deve ser 0', () {
        expect(controller.displayText, '0');
        controller.calculatePercentage();
        expect(controller.displayText, '0');
      });

      test('porcentagem de 100 deve ser 1', () {
        controller.appendNumber('1');
        controller.appendNumber('0');
        controller.appendNumber('0');
        controller.calculatePercentage();
        expect(controller.displayText, '1');
      });

      test('porcentagem em operação de subtração', () {
        controller.appendNumber('2');
        controller.appendNumber('0');
        controller.appendNumber('0');
        controller.setOperationType(OperationsType.subtraction);
        controller.appendNumber('5');
        controller.appendNumber('0');
        controller.calculatePercentage();
        expect(controller.displayText, '100');
      });

      test('porcentagem decimal', () {
        controller.appendNumber('5');
        controller.appendNumber('0');
        controller.appendDecimal();
        controller.appendNumber('5');
        controller.calculatePercentage();
        expect(controller.displayText, '0,505');
      });
    });

    group('Operações com decimais edge cases', () {
      test('deve calcular divisão com resultado decimal longo', () {
        controller.appendNumber('1');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('3');
        controller.calculateResult();

        expect(controller.displayText.contains(','), isTrue);
        final parts = controller.displayText.split(',');
        expect(parts[1].length, lessThanOrEqualTo(8));
      });

      test('deve remover zeros desnecessários do resultado', () {
        controller.appendNumber('2');
        controller.appendDecimal();
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.multiplication);
        controller.appendNumber('2');
        controller.calculateResult();

        expect(controller.displayText, '5');
      });

      test('deve manter precisão em operações decimais', () {
        controller.appendNumber('0');
        controller.appendDecimal();
        controller.appendNumber('1');
        controller.setOperationType(OperationsType.addition);
        controller.appendNumber('0');
        controller.appendDecimal();
        controller.appendNumber('2');
        controller.calculateResult();

        expect(controller.displayText, '0,3');
      });
    });

    group('Copiar e Colar', () {
      late String clipboardContent;

      setUp(() {
        clipboardContent = '';
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, (
              MethodCall methodCall,
            ) async {
              if (methodCall.method == 'Clipboard.setData') {
                final Map<String, dynamic> args =
                    methodCall.arguments as Map<String, dynamic>;
                clipboardContent = args['text'] as String;
                return null;
              }
              if (methodCall.method == 'Clipboard.getData') {
                return <String, dynamic>{'text': clipboardContent};
              }
              return null;
            });
      });

      tearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      test('deve copiar valor do display para clipboard', () async {
        controller.appendNumber('1');
        controller.appendNumber('2');
        controller.appendNumber('3');

        final success = await controller.copyToClipboard();
        expect(success, isTrue);
        expect(clipboardContent, '123');
      });

      test('não deve copiar quando em estado de erro', () async {
        controller.appendNumber('5');
        controller.setOperationType(OperationsType.division);
        controller.appendNumber('0');
        controller.calculateResult();
        expect(controller.hasError, isTrue);

        final success = await controller.copyToClipboard();
        expect(success, isFalse);
      });

      test('deve colar número válido do clipboard', () async {
        clipboardContent = '456';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(controller.displayText, '456');
      });

      test('deve colar número com vírgula decimal', () async {
        clipboardContent = '3,14';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(controller.displayText, '3,14');
      });

      test('deve colar número com milhar e vírgula decimal', () async {
        clipboardContent = '1.234,5';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(controller.displayText, '1.234,5');
      });

      test('deve recusar ponto ambíguo sem alterar o visor', () async {
        controller.appendNumber('7');

        for (final ambiguousText in ['3.141', '1.234', ' -1.250 ']) {
          clipboardContent = ambiguousText;

          final result = await controller.pasteFromClipboard();
          expect(result, PasteResult.ambiguousFormat);
          expect(controller.displayText, '7');
        }
      });

      test('deve rejeitar texto não numérico ao colar', () async {
        clipboardContent = 'abc';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.invalidFormat);
        expect(controller.displayText, '0');
      });

      test('deve rejeitar clipboard vazio', () async {
        clipboardContent = '';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.emptyClipboard);
      });

      test('deve atualizar display após colar valor válido', () async {
        controller.appendNumber('9');
        controller.appendNumber('9');
        expect(controller.displayText, '99');

        clipboardContent = '42';
        final result = await controller.pasteFromClipboard();

        expect(result, PasteResult.success);
        expect(controller.displayText, '42');
      });

      test('deve rejeitar número fora dos limites ao colar', () async {
        clipboardContent = '9999999999999999';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.outOfRange);
      });

      test('deve copiar sem separador de milhares', () async {
        clipboardContent = '1250,5';
        await controller.pasteFromClipboard();
        expect(controller.displayText, '1.250,5');

        final success = await controller.copyToClipboard();
        expect(success, isTrue);
        expect(clipboardContent, '1250,5');
      });

      test('valor copiado do visor pode ser colado de volta', () async {
        clipboardContent = '1250';
        await controller.pasteFromClipboard();
        expect(controller.displayText, '1.250');

        await controller.copyToClipboard();
        controller.clearDisplay();
        final result = await controller.pasteFromClipboard();

        expect(result, PasteResult.success);
        expect(controller.displayText, '1.250');
      });
    });

    group('porcentagem conforme o operador pendente', () {
      void typeOperation(
        String first,
        OperationsType operation,
        String second,
      ) {
        for (final digit in first.split('')) {
          controller.appendNumber(digit);
        }
        controller.setOperationType(operation);
        for (final digit in second.split('')) {
          controller.appendNumber(digit);
        }
      }

      test('após + calcula a porcentagem do primeiro operando', () {
        typeOperation('200', OperationsType.addition, '10');
        controller.calculatePercentage();
        expect(controller.displayText, '20');
      });

      test('após - calcula a porcentagem do primeiro operando', () {
        typeOperation('200', OperationsType.subtraction, '10');
        controller.calculatePercentage();
        expect(controller.displayText, '20');
      });

      test('após × divide o valor atual por 100', () {
        typeOperation('200', OperationsType.multiplication, '10');
        controller.calculatePercentage();
        expect(controller.displayText, '0,1');
      });

      test('após ÷ divide o valor atual por 100', () {
        typeOperation('200', OperationsType.division, '50');
        controller.calculatePercentage();
        expect(controller.displayText, '0,5');
      });

      test('200 × 10% = 20', () async {
        typeOperation('200', OperationsType.multiplication, '10');
        controller.calculatePercentage();
        await controller.calculateResult();
        expect(controller.displayText, '20');
      });

      test('200 + 10% = 220', () async {
        typeOperation('200', OperationsType.addition, '10');
        controller.calculatePercentage();
        await controller.calculateResult();
        expect(controller.displayText, '220');
      });
    });

    group('backspace sobre valores já calculados', () {
      test(
        'não altera um resultado formatado com separador de milhares',
        () async {
          for (final digit in '1000'.split('')) {
            controller.appendNumber(digit);
          }
          controller.setOperationType(OperationsType.addition);
          for (final digit in '234'.split('')) {
            controller.appendNumber(digit);
          }
          await controller.calculateResult();
          expect(controller.displayText, '1.234');

          controller.backspace();

          expect(controller.displayText, '1.234');
        },
      );

      test(
        'não altera o primeiro operando exibido após escolher o operador',
        () {
          controller.appendNumber('4');
          controller.appendNumber('2');
          controller.setOperationType(OperationsType.addition);

          controller.backspace();

          expect(controller.displayText, '42');
        },
      );

      test('volta a editar normalmente após digitar um novo número', () async {
        for (final digit in '1000'.split('')) {
          controller.appendNumber(digit);
        }
        controller.setOperationType(OperationsType.addition);
        controller.appendNumber('1');
        await controller.calculateResult();

        controller.appendNumber('7');
        controller.appendNumber('5');
        controller.backspace();

        expect(controller.displayText, '7');
      });
    });

    group('valor exato, colagem e recuperação de erro', () {
      late String clipboardContent;

      setUp(() {
        clipboardContent = '';
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              SystemChannels.platform,
              (methodCall) async => methodCall.method == 'Clipboard.getData'
                  ? <String, dynamic>{'text': clipboardContent}
                  : null,
            );
      });

      tearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(SystemChannels.platform, null);
      });

      Future<void> press(String keys) async {
        for (final key in keys.split('')) {
          switch (key) {
            case '+':
              controller.setOperationType(OperationsType.addition);
            case '-':
              controller.setOperationType(OperationsType.subtraction);
            case '*':
              controller.setOperationType(OperationsType.multiplication);
            case '/':
              controller.setOperationType(OperationsType.division);
            case '=':
              await controller.calculateResult();
            case ',':
              controller.appendDecimal();
            case '~':
              controller.toggleSign();
            case '%':
              controller.calculatePercentage();
            case '<':
              controller.backspace();
            default:
              controller.appendNumber(key);
          }
        }
      }

      Future<void> paste(String text) async {
        clipboardContent = text;
        expect(await controller.pasteFromClipboard(), PasteResult.success);
      }

      void expectNoError() {
        expect(controller.hasError, isFalse);
        expect(controller.state.errorType, isNull);
      }

      group('N01: sair do erro', () {
        setUp(() async {
          await press('5/0=');
          expect(controller.state.errorType, ErrorType.divisionByZero);
        });

        test('ao digitar um número', () async {
          await press('7');
          expectNoError();
          expect(controller.displayText, '7');
        });

        test('ao digitar a vírgula', () async {
          await press(',');
          expectNoError();
          expect(controller.displayText, '0,');
        });

        test('ao usar um resultado do histórico', () {
          controller.useHistoryResult(
            CalculationHistory(
              expression: '20 + 7',
              result: '27',
              timestamp: DateTime.utc(2026),
            ),
          );
          expectNoError();
          expect(controller.displayText, '27');
        });

        test('ao colar um valor', () async {
          await paste('42');
          expectNoError();
          expect(controller.displayText, '42');
        });
      });

      group('N03: valor colado no meio da conta', () {
        test('entra na operação pendente ao escolher outro operador', () async {
          await press('5+');
          await paste('3');
          await press('*2=');
          expect(controller.displayText, '16');
        });

        test('é substituído pelo próximo dígito', () async {
          await press('5+');
          await paste('3');
          await press('7=');
          expect(controller.displayText, '12');
        });

        test('trocar o operador sem operando não calcula nada', () async {
          await press('5+*');
          expect(controller.expressionDisplay, '5 ×');
          await press('2=');
          expect(controller.displayText, '10');
        });
      });

      group('M01: trocar o sinal', () {
        for (final (keys, expected) in [
          ('5~', '-5'),
          ('5~~', '5'),
          ('0~', '0'),
          ('5+3~=', '2'),
          ('~5', '5'),
          ('5~3', '-53'),
          ('1234~5', '-12345'),
          ('0,~5', '-0,5'),
          ('5~<', '0'),
          ('0,5~<<', '0'),
          ('12~<', '-1'),
          ('5+3=~', '-8'),
          ('5+3=~*2=', '-16'),
          ('5+3=~7', '7'),
          ('5-5=~', '0'),
          ('5+~=', '0'),
        ]) {
          test('"$keys" mostra $expected', () async {
            await press(keys);
            expect(controller.displayText, expected);
          });
        }

        test('é ignorado em estado de erro', () async {
          await press('5/0=~');
          expect(controller.state.errorType, ErrorType.divisionByZero);
        });
      });

      group('N05: porcentagem se comporta como resultado', () {
        test('apagar não altera o valor formatado', () async {
          await press('123456%');
          expect(controller.displayText, '1.234,56');
          await press('<');
          expect(controller.displayText, '1.234,56');
        });

        test('o próximo dígito substitui o valor', () async {
          await press('50%7');
          expect(controller.displayText, '7');
        });

        test('entra na operação pendente ao escolher outro operador', () async {
          await press('200+10%*2=');
          expect(controller.displayText, '440');
        });
      });

      group('B01: precisão no encadeamento', () {
        test('1 ÷ 3 × 3 resulta em 1, com ou sem = no meio', () async {
          await press('1/3=*3=');
          expect(controller.displayText, '1');
          controller.clearDisplay();
          await press('1/3*3=');
          expect(controller.displayText, '1');
        });

        test('número em notação científica não perde dígitos', () async {
          await press('123456789*1000*10/10/1000=');
          expect(controller.displayText, '123.456.789');
        });

        test('porcentagem usa o valor exato do visor', () async {
          await press('1/3=%*300=');
          expect(controller.displayText, '1');
        });

        test('valor colado mantém as casas que o visor não mostra', () async {
          await paste('0,3333333333333333');
          await press('*3=');
          expect(controller.displayText, '1');
        });

        test('0,1 + 0,2 − 0,3 resulta em 0', () async {
          await press('0,1+0,2-0,3=');
          expect(controller.displayText, '0');
        });

        test('digitar após um resultado descarta o valor exato', () async {
          await press('1/3=5*2=');
          expect(controller.displayText, '10');
        });

        test('limpar descarta os valores exatos', () async {
          await press('1/3=');
          controller.clearDisplay();
          await press('+2=');
          expect(controller.displayText, '2');
        });
      });
    });
  });
}
