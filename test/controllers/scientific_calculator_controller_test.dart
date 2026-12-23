import 'dart:async';

import 'package:calculator_05122025/controllers/scientific_calculator_controller.dart';
import 'package:calculator_05122025/models/calculation_history.dart';
import 'package:calculator_05122025/utils/constants/app_sizes.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:calculator_05122025/utils/enums/angle_mode.dart';
import 'package:calculator_05122025/utils/enums/paste_result.dart';
import 'package:calculator_05122025/utils/enums/scientific_error_type.dart';
import 'package:calculator_05122025/utils/enums/scientific_function_type.dart';
import 'package:calculator_05122025/utils/exceptions/scientific_calculation_exception.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../mocks/mock_expression_evaluator_service.dart';
import '../mocks/mock_logger_service.dart';
import '../mocks/mock_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ScientificCalculatorController controller;
  late MockExpressionEvaluatorService mockEvaluator;
  late MockLoggerService mockLogger;
  late MockStorageService mockStorageService;

  setUp(() {
    mockEvaluator = MockExpressionEvaluatorService();
    mockLogger = MockLoggerService();
    mockStorageService = MockStorageService();
    controller = ScientificCalculatorController(
      evaluator: mockEvaluator,
      logger: mockLogger,
      storageService: mockStorageService,
    );
  });

  group('ScientificCalculatorController', () {
    group('Estado inicial', () {
      test('expressionDisplay começa vazio', () {
        expect(controller.expressionDisplay, '');
      });

      test('resultDisplay começa em 0', () {
        expect(controller.resultDisplay, '0');
      });

      test('isShiftActive e isShiftLocked começam desligados', () {
        expect(controller.isShiftActive, false);
        expect(controller.isShiftLocked, false);
      });

      test('angleMode começa em DEG', () {
        expect(controller.angleMode, AngleMode.deg);
      });

      test('hasError começa falso', () {
        expect(controller.hasError, false);
      });
    });

    group('appendNumber / appendDecimal', () {
      test('primeiro dígito substitui o 0 inicial', () {
        mockEvaluator.resultToReturn = 5;
        controller.appendNumber('5');
        expect(controller.resultDisplay, '5');
      });

      test('dígitos seguintes concatenam', () {
        mockEvaluator.resultToReturn = 123;
        controller.appendNumber('1');
        controller.appendNumber('2');
        controller.appendNumber('3');
        expect(controller.resultDisplay, '123');
      });

      test('appendDecimal adiciona separador decimal uma única vez', () {
        mockEvaluator.resultToReturn = 1.5;
        controller.appendNumber('1');
        controller.appendDecimal();
        controller.appendNumber('5');
        controller.appendDecimal();
        expect(controller.resultDisplay, '1,5');
      });

      test('0 digitado como primeiro dígito de um novo número não some', () {
        mockEvaluator.resultToReturn = 5;
        controller.appendNumber('5');
        controller.setBinaryOperator('+');
        mockEvaluator.resultToReturn = 5;
        controller.appendNumber('0');
        expect(controller.expressionDisplay, '5 + 0');
      });

      test('appendNumber depois de erro limpa e recomeça', () {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.domainError,
        );
        controller.appendNumber('1');
        controller.calculateResult();
        expect(controller.hasError, true);

        mockEvaluator.exceptionToThrow = null;
        mockEvaluator.resultToReturn = 7;
        controller.appendNumber('7');
        expect(controller.hasError, false);
        expect(controller.resultDisplay, '7');
      });
    });

    group('calculatePercentage', () {
      test('divide o valor em edição por 100', () {
        mockEvaluator.resultToReturn = 0.5;
        controller.appendNumber('5');
        controller.appendNumber('0');
        controller.calculatePercentage();
        expect(controller.resultDisplay, '0,5');
      });

      test('sem nada em edição não faz nada', () {
        controller.calculatePercentage();
        expect(controller.expressionDisplay, '');
      });

      test('em estado de erro, limpa o erro assim como os demais botões', () {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.syntaxError,
        );
        controller.appendNumber('1');
        controller.calculateResult();
        expect(controller.hasError, true);

        controller.calculatePercentage();
        expect(controller.hasError, false);
      });
    });

    group('openParen / closeParen', () {
      test('parênteses aparecem na expressão', () {
        mockEvaluator.resultToReturn = 5;
        controller.openParen();
        controller.appendNumber('2');
        controller.setBinaryOperator('+');
        controller.appendNumber('3');
        controller.closeParen();
        expect(controller.expressionDisplay, '(2 + 3)');
      });
    });

    group('appendFunction — funções-prefixo', () {
      test('sin( não tenta avaliar (guarda de posição do preview)', () {
        controller.appendFunction(ScientificFunctionType.sin);
        expect(controller.expressionDisplay, 'sin(');
        expect(mockEvaluator.callCount, 0);
        expect(controller.resultDisplay, '0');
      });

      test('fechar o parêntese já avalia normalmente', () {
        controller.appendFunction(ScientificFunctionType.sin);
        mockEvaluator.resultToReturn = 0.5;
        controller.appendNumber('3');
        controller.appendNumber('0');
        controller.closeParen();
        expect(controller.expressionDisplay, 'sin(30)');
        expect(controller.resultDisplay, '0,5');
      });

      test('auto-closure no preview fecha parênteses pendentes', () {
        controller.appendFunction(ScientificFunctionType.sin);
        mockEvaluator.resultToReturn = 0.5;
        controller.appendNumber('3');
        expect(mockEvaluator.lastExpression, 'sin(3)');
      });

      test('asin( é diferente de sin(', () {
        controller.appendFunction(ScientificFunctionType.asin);
        expect(controller.expressionDisplay, 'asin(');
      });
    });

    group('appendFunction — pós-fixos', () {
      test('fatorial aplica direto ao número digitado', () {
        mockEvaluator.resultToReturn = 120;
        controller.appendNumber('5');
        controller.appendFunction(ScientificFunctionType.factorial);
        expect(controller.expressionDisplay, '5!');
      });

      test('quadrado', () {
        mockEvaluator.resultToReturn = 16;
        controller.appendNumber('4');
        controller.appendFunction(ScientificFunctionType.square);
        expect(controller.expressionDisplay, '4²');
      });
    });

    group('appendFunction — açúcar 10^x / e^x', () {
      test('10^x insere número 10 e o operador ^', () {
        mockEvaluator.resultToReturn = 1000;
        controller.appendFunction(ScientificFunctionType.exp10);
        controller.appendNumber('3');
        expect(controller.expressionDisplay, '10 ^ 3');
      });

      test('e^x insere a constante e e o operador ^', () {
        mockEvaluator.resultToReturn = 1;
        controller.appendFunction(ScientificFunctionType.expE);
        controller.appendNumber('0');
        expect(controller.expressionDisplay, 'e ^ 0');
      });
    });

    group('appendFunction — SHIFT auto-reset', () {
      test(
        'toque momentâneo desliga sozinho após função com variante SHIFT',
        () {
          controller.toggleShift();
          expect(controller.isShiftActive, true);
          controller.appendFunction(ScientificFunctionType.asin);
          expect(controller.isShiftActive, false);
        },
      );

      test('lockShift mantém isShiftActive ligado entre múltiplas funções', () {
        controller.lockShift();
        expect(controller.isShiftActive, true);
        expect(controller.isShiftLocked, true);
        controller.appendFunction(ScientificFunctionType.asin);
        expect(controller.isShiftActive, true);
        controller.appendFunction(ScientificFunctionType.acos);
        expect(controller.isShiftActive, true);
      });
    });

    group('appendConstant', () {
      test('π isolado', () {
        mockEvaluator.resultToReturn = 3.14;
        controller.appendConstant('π');
        expect(controller.expressionDisplay, 'π');
      });

      test('número seguido de constante insere × na exibição', () {
        mockEvaluator.resultToReturn = 6.28;
        controller.appendNumber('2');
        controller.appendConstant('π');
        expect(controller.expressionDisplay, '2 × π');
      });
    });

    group('setBinaryOperator — sinal unário', () {
      test('- no início vira sinal unário, não operador binário', () {
        controller.setBinaryOperator('-');
        controller.appendNumber('3');
        expect(controller.expressionDisplay, '-3');
      });

      test('- depois de um número é subtração binária', () {
        mockEvaluator.resultToReturn = -2;
        controller.appendNumber('3');
        controller.setBinaryOperator('-');
        controller.appendNumber('5');
        expect(controller.expressionDisplay, '3 - 5');
      });

      test('- depois de um pós-fixo é subtração binária', () {
        controller.appendNumber('3');
        controller.appendFunction(ScientificFunctionType.factorial);
        mockEvaluator.resultToReturn = 1;
        controller.setBinaryOperator('-');
        controller.appendNumber('5');
        expect(controller.expressionDisplay, '3! - 5');
      });

      test('--3 encadeia dois sinais unários', () {
        controller.setBinaryOperator('-');
        controller.setBinaryOperator('-');
        controller.appendNumber('3');
        expect(controller.expressionDisplay, '--3');
      });
    });

    group('setBinaryOperator — xʸ e nPr desligam SHIFT quando não travado', () {
      test('xʸ (^) desliga SHIFT momentâneo após uso', () {
        controller.toggleShift();
        controller.appendNumber('2');
        controller.setBinaryOperator('^');
        expect(controller.isShiftActive, false);
      });

      test('nPr (P) desliga SHIFT momentâneo após uso', () {
        controller.toggleShift();
        controller.appendNumber('5');
        controller.setBinaryOperator('P');
        expect(controller.isShiftActive, false);
      });

      test('+ não mexe no SHIFT', () {
        controller.toggleShift();
        controller.appendNumber('2');
        controller.setBinaryOperator('+');
        expect(controller.isShiftActive, true);
      });
    });

    group('calculateResult', () {
      test('sucesso: mostra resultado formatado e reseta a expressão', () {
        mockEvaluator.resultToReturn = 5;
        controller.appendNumber('2');
        controller.setBinaryOperator('+');
        controller.appendNumber('3');
        controller.calculateResult();
        expect(controller.resultDisplay, '5');
        expect(controller.expressionDisplay, '');
      });

      test('resultado vira ponto de partida para o próximo cálculo', () {
        mockEvaluator.resultToReturn = 5;
        controller.appendNumber('2');
        controller.setBinaryOperator('+');
        controller.appendNumber('3');
        controller.calculateResult();

        mockEvaluator.resultToReturn = 15;
        controller.setBinaryOperator('×');
        controller.appendNumber('3');
        expect(mockEvaluator.lastExpression, '5 × 3');
      });

      test(
        'dígito digitado logo após = começa um número novo em vez de grudar no resultado anterior',
        () {
          mockEvaluator.resultToReturn = 5;
          controller.appendNumber('2');
          controller.setBinaryOperator('+');
          controller.appendNumber('3');
          controller.calculateResult();
          expect(controller.resultDisplay, '5');

          mockEvaluator.resultToReturn = 7;
          controller.appendNumber('7');
          expect(mockEvaluator.lastExpression, '7');
        },
      );

      test(
        'decimal digitado logo após = começa um número novo (0,) em vez de anexar ao resultado anterior',
        () {
          mockEvaluator.resultToReturn = 5;
          controller.appendNumber('2');
          controller.setBinaryOperator('+');
          controller.appendNumber('3');
          controller.calculateResult();

          mockEvaluator.resultToReturn = 0.5;
          controller.appendDecimal();
          controller.appendNumber('5');
          expect(mockEvaluator.lastExpression, '0,5');
        },
      );

      test(
        'backspace editando o resultado herdado permite continuar digitando por cima sem resetar',
        () {
          mockEvaluator.resultToReturn = 15;
          controller.appendNumber('1');
          controller.appendNumber('5');
          controller.setBinaryOperator('+');
          controller.appendNumber('0');
          controller.calculateResult();
          expect(controller.resultDisplay, '15');

          controller.backspace();
          mockEvaluator.resultToReturn = 12;
          controller.appendNumber('2');
          expect(mockEvaluator.lastExpression, '12');
        },
      );

      test(
        'erro: liga hasError, zera o resultDisplay e preserva a expressão para correção',
        () {
          mockEvaluator.exceptionToThrow = const ScientificCalculationException(
            ScientificErrorType.divisionByZero,
          );
          controller.appendNumber('5');
          controller.setBinaryOperator('÷');
          controller.appendNumber('0');
          controller.calculateResult();
          expect(controller.hasError, true);
          expect(
            controller.state.errorType,
            ScientificErrorType.divisionByZero,
          );
          expect(controller.resultDisplay, '0');
          expect(controller.expressionDisplay, '5 ÷ 0');
        },
      );

      test('erro: backspace limpa o erro e remove o último elemento', () {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.divisionByZero,
        );
        controller.appendNumber('5');
        controller.setBinaryOperator('÷');
        controller.appendNumber('0');
        controller.calculateResult();

        mockEvaluator.exceptionToThrow = null;
        mockEvaluator.resultToReturn = 5;
        controller.backspace();

        expect(controller.hasError, false);
        expect(controller.state.errorType, isNull);
        expect(controller.expressionDisplay, '5 ÷');
      });

      test('erro: dígito digitado depois descarta a expressão com erro', () {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.divisionByZero,
        );
        controller.appendNumber('5');
        controller.setBinaryOperator('÷');
        controller.appendNumber('0');
        controller.calculateResult();

        mockEvaluator.exceptionToThrow = null;
        mockEvaluator.resultToReturn = 7;
        controller.appendNumber('7');

        expect(controller.hasError, false);
        expect(controller.expressionDisplay, '');
      });

      test('= sem nada digitado não faz nada', () {
        controller.calculateResult();
        expect(mockEvaluator.callCount, 0);
        expect(controller.resultDisplay, '0');
      });

      test('= em estado de erro não faz nada', () {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.syntaxError,
        );
        controller.appendNumber('1');
        controller.calculateResult();
        final callsAfterError = mockEvaluator.callCount;
        controller.calculateResult();
        expect(mockEvaluator.callCount, callsAfterError);
      });
    });

    group('backspace', () {
      test('remove um caractere de currentInput em digitação', () {
        mockEvaluator.resultToReturn = 12;
        controller.appendNumber('1');
        controller.appendNumber('2');
        controller.appendNumber('3');
        controller.backspace();
        expect(controller.resultDisplay, '12');
      });

      test('remove o último token quando currentInput já está resetado', () {
        mockEvaluator.resultToReturn = 5;
        controller.appendNumber('5');
        controller.setBinaryOperator('+');
        controller.backspace();
        expect(controller.expressionDisplay, '5');
      });

      test(
        'remove o par unaryFunction + openParen de uma função recém-aberta',
        () {
          controller.appendFunction(ScientificFunctionType.sin);
          expect(controller.expressionDisplay, 'sin(');
          controller.backspace();
          expect(controller.expressionDisplay, '');
        },
      );

      test('não remove o par se já houver conteúdo dentro dos parênteses', () {
        controller.appendFunction(ScientificFunctionType.sin);
        mockEvaluator.resultToReturn = 0;
        controller.appendNumber('3');
        controller.backspace();
        expect(controller.expressionDisplay, 'sin(');
      });

      test('backspace em estado inicial não faz nada', () {
        controller.backspace();
        expect(controller.expressionDisplay, '');
      });

      test(
        'apagar o único dígito digitado volta resultDisplay para 0',
        () {
          mockEvaluator.resultToReturn = 7;
          controller.appendNumber('7');
          expect(controller.resultDisplay, '7');
          controller.backspace();
          expect(controller.resultDisplay, '0');
        },
      );

      test(
        'apagar o último token restante volta resultDisplay para 0',
        () {
          mockEvaluator.resultToReturn = 5;
          controller.appendNumber('5');
          controller.setBinaryOperator('+');
          controller.backspace();
          expect(controller.expressionDisplay, '5');
          expect(controller.resultDisplay, '5');
          controller.backspace();
          expect(controller.expressionDisplay, '');
          expect(controller.resultDisplay, '0');
        },
      );
    });

    group('clearAll', () {
      test(
        'limpa a expressão mas preserva memória, ângulo e SHIFT travado',
        () {
          mockEvaluator.resultToReturn = 7;
          controller.appendNumber('7');
          controller.memoryAdd();
          controller.toggleAngleMode();
          controller.lockShift();

          controller.appendNumber('9');
          controller.clearAll();

          expect(controller.expressionDisplay, '');
          expect(controller.state.hasMemoryValue, true);
          expect(controller.state.memoryValue, 7);
          expect(controller.angleMode, AngleMode.rad);
          expect(controller.isShiftLocked, true);
        },
      );
    });

    group('Memória', () {
      test('M+ soma o último resultDisplay válido à memória', () {
        mockEvaluator.resultToReturn = 5;
        controller.appendNumber('5');
        controller.memoryAdd();
        expect(controller.state.hasMemoryValue, true);
        expect(controller.state.memoryValue, 5);
      });

      test('M- subtrai o último resultDisplay válido da memória', () {
        mockEvaluator.resultToReturn = 10;
        controller.appendNumber('1');
        controller.appendNumber('0');
        controller.memoryAdd();

        mockEvaluator.resultToReturn = 4;
        controller.clearAll();
        controller.appendNumber('4');
        controller.memorySubtract();

        expect(controller.state.memoryValue, 6);
      });

      test('M+ sem expressão válida é ignorado', () {
        controller.memoryAdd();
        expect(controller.state.hasMemoryValue, false);
      });

      test('MC zera a memória sem alterar a expressão em edição', () {
        mockEvaluator.resultToReturn = 5;
        controller.appendNumber('5');
        controller.memoryAdd();
        controller.clearAll();

        mockEvaluator.resultToReturn = 9;
        controller.appendNumber('9');
        controller.memoryClear();
        expect(controller.state.hasMemoryValue, false);
        expect(controller.state.memoryValue, 0);
        expect(controller.resultDisplay, '9');
      });

      test('MR desabilitado (sem efeito) quando não há memória guardada', () {
        mockEvaluator.resultToReturn = 2;
        controller.appendNumber('2');
        controller.memoryRecall();
        expect(controller.resultDisplay, '2');
      });

      test('MR insere valor canônico, sem separador de milhar', () {
        mockEvaluator.resultToReturn = 1500;
        controller.appendNumber('1');
        controller.appendNumber('5');
        controller.appendNumber('0');
        controller.appendNumber('0');
        controller.memoryAdd();

        controller.clearAll();
        mockEvaluator.resultToReturn = 1501;
        controller.setBinaryOperator('+');
        controller.appendNumber('1');
        controller.memoryRecall();
        expect(mockEvaluator.lastExpression, contains('1500'));
        expect(mockEvaluator.lastExpression, isNot(contains('1.500')));
      });

      test(
        'MR depois de um número já completo produz multiplicação implícita',
        () {
          mockEvaluator.resultToReturn = 5;
          controller.appendNumber('5');
          controller.memoryAdd();

          controller.clearAll();
          controller.appendNumber('2');
          mockEvaluator.resultToReturn = 10;
          controller.memoryRecall();
          expect(controller.expressionDisplay, '2 × 5');
        },
      );
    });

    group('Preview em tempo real', () {
      test(
        'erro no preview limpa o valor, sem propagar exceção',
        () {
          mockEvaluator.resultToReturn = 5;
          controller.appendNumber('5');
          expect(controller.resultDisplay, '5');

          mockEvaluator.exceptionToThrow = const ScientificCalculationException(
            ScientificErrorType.syntaxError,
          );
          controller.setBinaryOperator('+');
          controller.appendNumber('3');
          expect(controller.resultDisplay, '');
          expect(controller.hasError, false);
        },
      );

      test(
        'guarda: não avalia enquanto espera operando após operador binário',
        () {
          mockEvaluator.resultToReturn = 5;
          controller.appendNumber('5');
          final callsBefore = mockEvaluator.callCount;
          controller.setBinaryOperator('+');
          expect(mockEvaluator.callCount, callsBefore);
        },
      );

      test('guarda: não avalia logo após sinal unário', () {
        controller.setBinaryOperator('-');
        expect(mockEvaluator.callCount, 0);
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
          final persisted = await mockStorageService.loadHistory(
            key: AppStrings.prefScientificHistoryKey,
          );
          return persisted.value.map((entry) => entry.expression).toList();
        }

        List<String> visibleExpressions() =>
            controller.history.map((entry) => entry.expression).toList();

        Future<void> calculateOnePlusTwo() async {
          mockEvaluator.resultToReturn = 3;
          controller.appendNumber('1');
          controller.setBinaryOperator('+');
          controller.appendNumber('2');
          await controller.calculateResult();
        }

        late Completer<void> loadGate;

        setUp(() async {
          await mockStorageService.saveHistory([
            savedEntry('recente'),
            savedEntry('antiga'),
          ], key: AppStrings.prefScientificHistoryKey);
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
          ], key: AppStrings.prefScientificHistoryKey);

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
          await mockStorageService.saveHistory([
            savedEntry('lida'),
          ], key: AppStrings.prefScientificHistoryKey);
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
          final disposedController = ScientificCalculatorController(
            evaluator: mockEvaluator,
            logger: mockLogger,
            storageService: mockStorageService,
          );
          controller = disposedController;
          final loading = disposedController.loadHistory();
          await calculateOnePlusTwo();
          disposedController.dispose();
          controller = ScientificCalculatorController(
            evaluator: mockEvaluator,
            logger: mockLogger,
            storageService: mockStorageService,
          );
          loadGate.complete();

          await expectLater(loading, completes);
          expect(await persistedExpressions(), ['1 + 2', 'recente', 'antiga']);
        });
      });

      test('loadHistory popula o histórico a partir do storage', () async {
        await mockStorageService.saveHistory([
          CalculationHistory(
            expression: '2 + 2',
            result: '4',
            timestamp: DateTime.now().toUtc(),
          ),
        ], key: 'scientific_calculation_history');

        await controller.loadHistory();

        expect(controller.history.length, 1);
        expect(controller.history.first.expression, '2 + 2');
      });

      test(
        'calculateResult com sucesso adiciona uma entrada ao histórico e persiste',
        () async {
          mockEvaluator.resultToReturn = 5;
          controller.appendNumber('2');
          controller.setBinaryOperator('+');
          controller.appendNumber('3');
          await controller.calculateResult();

          expect(controller.history.length, 1);
          expect(controller.history.first.result, '5');

          final persisted = await mockStorageService.loadHistory(
            key: 'scientific_calculation_history',
          );
          expect(persisted.value.length, 1);
        },
      );

      test('calculateResult com erro não adiciona ao histórico', () async {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.syntaxError,
        );
        controller.appendNumber('2');
        controller.setBinaryOperator('+');
        controller.appendNumber('3');
        await controller.calculateResult();

        expect(controller.history, isEmpty);
      });

      test(
        'clearHistory esvazia o histórico em memória e persiste a limpeza',
        () async {
          mockEvaluator.resultToReturn = 5;
          controller.appendNumber('2');
          controller.setBinaryOperator('+');
          controller.appendNumber('3');
          await controller.calculateResult();
          expect(controller.history.length, 1);

          await controller.clearHistory();

          expect(controller.history, isEmpty);
        },
      );

      test('useHistoryResult carrega o resultado de volta para edição', () {
        final item = CalculationHistory(
          expression: '3 × 4',
          result: '12',
          timestamp: DateTime.now().toUtc(),
        );
        controller.useHistoryResult(item);

        expect(controller.resultDisplay, '12');
        expect(controller.hasError, false);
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

      test(
        'deve copiar o resultado atual para a área de transferência',
        () async {
          mockEvaluator.resultToReturn = 8;
          controller.appendNumber('8');

          final success = await controller.copyToClipboard();
          expect(success, isTrue);
          expect(clipboardContent, '8');
        },
      );

      test('não deve copiar quando em estado de erro', () async {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.divisionByZero,
        );
        controller.appendNumber('5');
        controller.setBinaryOperator('÷');
        controller.appendNumber('0');
        await controller.calculateResult();
        expect(controller.hasError, isTrue);

        final success = await controller.copyToClipboard();
        expect(success, isFalse);
      });

      test('deve colar número válido do clipboard', () async {
        mockEvaluator.resultToReturn = 456;
        clipboardContent = '456';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(controller.resultDisplay, '456');
      });

      test('deve colar número com vírgula decimal', () async {
        mockEvaluator.resultToReturn = 3.14;
        clipboardContent = '3,14';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(controller.resultDisplay, '3,14');
      });

      test('deve continuar a expressão existente ao colar', () async {
        mockEvaluator.resultToReturn = 5;
        controller.appendNumber('5');
        controller.setBinaryOperator('+');

        mockEvaluator.resultToReturn = 8;
        clipboardContent = '3';
        final result = await controller.pasteFromClipboard();

        expect(result, PasteResult.success);
        expect(controller.expressionDisplay, '5 + 3');
      });

      test('deve rejeitar texto não numérico ao colar', () async {
        clipboardContent = 'abc';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.invalidFormat);
      });

      test('deve rejeitar clipboard vazio', () async {
        clipboardContent = '';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.emptyClipboard);
      });

      test('deve aceitar número grande ao colar', () async {
        clipboardContent = '1e20';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(controller.state.currentInput, '100000000000000000000');
      });

      test('deve rejeitar número não finito ao colar', () async {
        clipboardContent = '1e999';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.invalidFormat);
      });

      test('deve recusar ponto ambíguo sem alterar a expressão', () async {
        clipboardContent = '3.141';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.ambiguousFormat);
        expect(controller.state.currentInput, isEmpty);
      });

      test('valor copiado do visor pode ser colado de volta', () async {
        mockEvaluator.resultToReturn = 1250;
        clipboardContent = '1250';
        await controller.pasteFromClipboard();
        expect(controller.resultDisplay, '1.250');

        await controller.copyToClipboard();
        expect(clipboardContent, '1250');

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(controller.resultDisplay, '1.250');
      });

      test('deve copiar zero no estado inicial', () async {
        final success = await controller.copyToClipboard();
        expect(success, isTrue);
        expect(clipboardContent, '0');
      });

      test('deve colar decimal com ponto iniciado por zero', () async {
        clipboardContent = '0.123';

        final result = await controller.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(controller.state.currentInput, '0,123');
      });
    });

    group('com avaliador real', () {
      late ScientificCalculatorController realController;

      void typeNumber(String digits) {
        for (final character in digits.split('')) {
          if (character == ',') {
            realController.appendDecimal();
          } else {
            realController.appendNumber(character);
          }
        }
      }

      setUp(() {
        realController = ScientificCalculatorController(
          logger: mockLogger,
          storageService: mockStorageService,
        );
      });

      group('porcentagem', () {
        test('após + usa a porcentagem do total acumulado', () {
          typeNumber('200');
          realController.setBinaryOperator('+');
          typeNumber('10');
          realController.calculatePercentage();

          expect(realController.expressionDisplay, '200 + 20');
          expect(realController.resultDisplay, '220');
        });

        test('após - usa a porcentagem do total acumulado', () {
          typeNumber('100');
          realController.setBinaryOperator('-');
          typeNumber('10');
          realController.calculatePercentage();

          expect(realController.expressionDisplay, '100 - 10');
        });

        test('após × divide o valor por 100', () {
          typeNumber('200');
          realController.setBinaryOperator('×');
          typeNumber('10');
          realController.calculatePercentage();

          expect(realController.expressionDisplay, '200 × 0,1');
          expect(realController.resultDisplay, '20');
        });

        test('após ÷ divide o valor por 100', () {
          typeNumber('50');
          realController.setBinaryOperator('÷');
          typeNumber('50');
          realController.calculatePercentage();

          expect(realController.expressionDisplay, '50 ÷ 0,5');
        });

        test('usa o total de toda a expressão anterior', () {
          typeNumber('2');
          realController.setBinaryOperator('×');
          typeNumber('3');
          realController.setBinaryOperator('+');
          typeNumber('10');
          realController.calculatePercentage();

          expect(realController.expressionDisplay, '2 × 3 + 0,6');
        });
      });

      group('fechamento automático de parênteses', () {
        test(
          '= fecha os parênteses abertos e grava a expressão completa',
          () async {
            realController.appendFunction(ScientificFunctionType.sin);
            typeNumber('30');
            await realController.calculateResult();

            expect(realController.hasError, false);
            expect(realController.resultDisplay, '0,5');
            expect(realController.history.first.expression, 'sin(30)');
          },
        );

        test(
          'parêntese de fechamento sem abertura é ignorado',
          () async {
            typeNumber('5');
            realController.closeParen();
            await realController.calculateResult();

            expect(realController.hasError, false);
            expect(realController.resultDisplay, '5');
          },
        );
      });

      group('precisão numérica', () {
        test('0,1 + 0,2 - 0,3 resulta em 0', () async {
          typeNumber('0,1');
          realController.setBinaryOperator('+');
          typeNumber('0,2');
          realController.setBinaryOperator('-');
          typeNumber('0,3');
          await realController.calculateResult();

          expect(realController.resultDisplay, '0');
        });

        test('sin(180) em graus resulta em 0', () async {
          realController.appendFunction(ScientificFunctionType.sin);
          typeNumber('180');
          await realController.calculateResult();

          expect(realController.resultDisplay, '0');
        });

        test('cos(90) em graus resulta em 0', () async {
          realController.appendFunction(ScientificFunctionType.cos);
          typeNumber('90');
          await realController.calculateResult();

          expect(realController.resultDisplay, '0');
        });

        test('tan(90) em graus gera erro de domínio', () async {
          realController.appendFunction(ScientificFunctionType.tan);
          typeNumber('90');
          await realController.calculateResult();

          expect(realController.hasError, true);
          expect(
            realController.state.errorType,
            ScientificErrorType.domainError,
          );
        });

        test('18! é calculado e exibido em notação científica', () async {
          typeNumber('18');
          realController.appendFunction(ScientificFunctionType.factorial);
          await realController.calculateResult();

          expect(realController.hasError, false);
          expect(realController.resultDisplay, '6,4024e15');
        });

        test('memória preserva a precisão completa do valor', () {
          typeNumber('1');
          realController.setBinaryOperator('÷');
          typeNumber('3');
          realController.memoryAdd();
          realController.clearAll();
          realController.memoryRecall();

          expect(realController.expressionDisplay.length, greaterThan(10));
        });
      });

      group('entrada', () {
        test(
          'vírgula decimal sem dígitos antes do operador é aceita',
          () async {
            typeNumber('5,');
            realController.setBinaryOperator('+');
            typeNumber('3');
            await realController.calculateResult();

            expect(realController.hasError, false);
            expect(realController.resultDisplay, '8');
          },
        );

        test('cada toque notifica os listeners uma única vez', () {
          var notifyCount = 0;
          realController.addListener(() => notifyCount++);

          realController.appendNumber('5');

          expect(notifyCount, 1);
        });
      });

      group('correções da Etapa 5', () {
        Future<void> press(String keys) async {
          for (final key in keys.split('')) {
            switch (key) {
              case '+' || '-' || '×' || '÷' || '^' || 'P':
                realController.setBinaryOperator(key);
              case '(':
                realController.openParen();
              case ')':
                realController.closeParen();
              case '²':
                realController.appendFunction(ScientificFunctionType.square);
              case '=':
                await realController.calculateResult();
              case '<':
                realController.backspace();
              default:
                typeNumber(key);
            }
          }
        }

        void expectResult(String expected) {
          expect(realController.hasError, isFalse);
          expect(realController.resultDisplay, expected);
        }

        group('B02: operador sem operando', () {
          test('no início da expressão é ignorado', () async {
            await press('+5=');
            expectResult('5');
          });

          test('depois de "(" é ignorado', () async {
            await press('(×5+1)=');
            expectResult('6');
          });

          test('substitui o operador anterior', () async {
            await press('5+×3=');
            expectResult('15');
          });

          test('menos continua sendo sinal depois de outro operador', () async {
            await press('5×-3=');
            expectResult('-15');
          });
        });

        group('N11: fechar parêntese', () {
          test('sem parêntese aberto é ignorado', () async {
            await press('5)');
            expect(realController.expressionDisplay, '');
            await press('+2=');
            expectResult('7');
          });

          test('não fecha mais parênteses do que os abertos', () async {
            await press('(5+1))');
            expect(realController.expressionDisplay, '(5 + 1)');
          });
        });

        group('B03: apagar sobre resultado negativo', () {
          test('não deixa um sinal de menos solto', () async {
            await press('5-8=<+2=');
            expectResult('2');
          });

          test('mantém o sinal enquanto restar um dígito', () async {
            await press('5-28=<+4=');
            expectResult('2');
          });
        });

        test('B05: para de aceitar dígitos no 15º', () async {
          await press('9' * 20);
          expect(realController.state.currentInput, '9' * 15);
        });

        group('N06: potência de número negativo', () {
          test('eleva o resultado negativo inteiro', () async {
            await press('5-8=²');
            expect(realController.expressionDisplay, '(-3)²');
            await press('=');
            expectResult('9');
          });

          test('eleva o valor negativo da memória', () async {
            await press('5-8=');
            realController.memoryAdd();
            realController.clearAll();
            realController.memoryRecall();
            await press('^2=');
            expectResult('9');
          });

          test('sinal digitado antes do número continua fora', () async {
            await press('-3²=');
            expectResult('-9');
          });
        });

        group('N08: prévia e memória após expressão inválida', () {
          test('limpa a prévia e M+ não guarda valor antigo', () async {
            await press('5÷0');
            expect(realController.resultDisplay, '');
            realController.memoryAdd();
            expect(realController.state.hasMemoryValue, isFalse);
          });

          test(
            'volta a mostrar a prévia quando a expressão é válida',
            () async {
              await press('5÷0,5');
              expectResult('10');
            },
          );

          test('não copia uma prévia vazia', () async {
            await press('5÷0');
            expect(await realController.copyToClipboard(), isFalse);
          });

          test(
            'M+ guarda o valor exato visível com operador pendente',
            () async {
              await press('1÷3×');
              realController.memoryAdd();
              expect(realController.state.memoryValue, closeTo(1 / 3, 1e-14));
            },
          );

          test('M+ não guarda nada depois de = com erro', () async {
            await press('5÷0=');
            realController.memoryAdd();
            expect(realController.state.hasMemoryValue, isFalse);
          });
        });

        group('N09: histórico', () {
          test('não registra quando a expressão é só um número', () async {
            await press('5===');
            realController.clearAll();
            await press('-7=');
            expect(realController.history, isEmpty);
          });

          test('registra a multiplicação implícita com a memória', () async {
            await press('5');
            realController.memoryAdd();
            realController.clearAll();
            await press('2');
            realController.memoryRecall();
            await press('=');
            expect(realController.history.single.expression, '2 × 5');
          });

          test('= repetido após uma conta registra só a conta', () async {
            await press('2+3===');
            expect(realController.history.single.expression, '2 + 3');
          });
        });
      });
    });
  });
}
