import 'dart:async';

import 'package:calculator_05122025/domain/constants/history_limits.dart';
import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/domain/enums/angle_mode.dart';
import 'package:calculator_05122025/domain/enums/scientific_error_type.dart';
import 'package:calculator_05122025/domain/enums/scientific_function_type.dart';
import 'package:calculator_05122025/domain/exceptions/scientific_calculation_exception.dart';
import 'package:calculator_05122025/presentation/scientific/scientific_calculator_view_model.dart';
import 'package:calculator_05122025/presentation/shared/clipboard/paste_result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../mocks/mock_app_logger.dart';
import '../../mocks/mock_clipboard_gateway.dart';
import '../../mocks/mock_expression_evaluator_service.dart';
import '../../mocks/mock_history_repository.dart';

void main() {
  late ScientificCalculatorViewModel viewModel;
  late MockExpressionEvaluatorService mockEvaluator;
  late MockAppLogger mockLogger;
  late MockHistoryRepository mockHistoryRepository;
  late MockClipboardGateway mockClipboard;

  setUp(() {
    mockEvaluator = MockExpressionEvaluatorService();
    mockLogger = MockAppLogger();
    mockHistoryRepository = MockHistoryRepository();
    mockClipboard = MockClipboardGateway();
    viewModel = ScientificCalculatorViewModel(
      evaluator: mockEvaluator,
      logger: mockLogger,
      historyRepository: mockHistoryRepository,
      clipboard: mockClipboard,
    );
  });

  group('ScientificCalculatorViewModel', () {
    group('Estado inicial', () {
      test('expressionDisplay começa vazio', () {
        expect(viewModel.expressionDisplay, '');
      });

      test('resultDisplay começa em 0', () {
        expect(viewModel.resultDisplay, '0');
      });

      test('isShiftActive e isShiftLocked começam desligados', () {
        expect(viewModel.isShiftActive, false);
        expect(viewModel.isShiftLocked, false);
      });

      test('angleMode começa em DEG', () {
        expect(viewModel.angleMode, AngleMode.deg);
      });

      test('hasError começa falso', () {
        expect(viewModel.hasError, false);
      });
    });

    group('appendNumber / appendDecimal', () {
      test('primeiro dígito substitui o 0 inicial', () {
        mockEvaluator.resultToReturn = 5;
        viewModel.appendNumber('5');
        expect(viewModel.resultDisplay, '5');
      });

      test('dígitos seguintes concatenam', () {
        mockEvaluator.resultToReturn = 123;
        viewModel.appendNumber('1');
        viewModel.appendNumber('2');
        viewModel.appendNumber('3');
        expect(viewModel.resultDisplay, '123');
      });

      test('appendDecimal adiciona separador decimal uma única vez', () {
        mockEvaluator.resultToReturn = 1.5;
        viewModel.appendNumber('1');
        viewModel.appendDecimal();
        viewModel.appendNumber('5');
        viewModel.appendDecimal();
        expect(viewModel.resultDisplay, '1,5');
      });

      test('0 digitado como primeiro dígito de um novo número não some', () {
        mockEvaluator.resultToReturn = 5;
        viewModel.appendNumber('5');
        viewModel.setBinaryOperator('+');
        mockEvaluator.resultToReturn = 5;
        viewModel.appendNumber('0');
        expect(viewModel.expressionDisplay, '5 + 0');
      });

      test('appendNumber depois de erro limpa e recomeça', () {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.domainError,
        );
        viewModel.appendNumber('1');
        viewModel.calculateResult();
        expect(viewModel.hasError, true);

        mockEvaluator.exceptionToThrow = null;
        mockEvaluator.resultToReturn = 7;
        viewModel.appendNumber('7');
        expect(viewModel.hasError, false);
        expect(viewModel.resultDisplay, '7');
      });
    });

    group('calculatePercentage', () {
      test('divide o valor em edição por 100', () {
        mockEvaluator.resultToReturn = 0.5;
        viewModel.appendNumber('5');
        viewModel.appendNumber('0');
        viewModel.calculatePercentage();
        expect(viewModel.resultDisplay, '0,5');
      });

      test('sem nada em edição não faz nada', () {
        viewModel.calculatePercentage();
        expect(viewModel.expressionDisplay, '');
      });

      test('em estado de erro, limpa o erro assim como os demais botões', () {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.syntaxError,
        );
        viewModel.appendNumber('1');
        viewModel.calculateResult();
        expect(viewModel.hasError, true);

        viewModel.calculatePercentage();
        expect(viewModel.hasError, false);
      });
    });

    group('openParen / closeParen', () {
      test('parênteses aparecem na expressão', () {
        mockEvaluator.resultToReturn = 5;
        viewModel.openParen();
        viewModel.appendNumber('2');
        viewModel.setBinaryOperator('+');
        viewModel.appendNumber('3');
        viewModel.closeParen();
        expect(viewModel.expressionDisplay, '(2 + 3)');
      });
    });

    group('appendFunction — funções-prefixo', () {
      test('sin( não tenta avaliar (guarda de posição do preview)', () {
        viewModel.appendFunction(ScientificFunctionType.sin);
        expect(viewModel.expressionDisplay, 'sin(');
        expect(mockEvaluator.callCount, 0);
        expect(viewModel.resultDisplay, '0');
      });

      test('fechar o parêntese já avalia normalmente', () {
        viewModel.appendFunction(ScientificFunctionType.sin);
        mockEvaluator.resultToReturn = 0.5;
        viewModel.appendNumber('3');
        viewModel.appendNumber('0');
        viewModel.closeParen();
        expect(viewModel.expressionDisplay, 'sin(30)');
        expect(viewModel.resultDisplay, '0,5');
      });

      test('auto-closure no preview fecha parênteses pendentes', () {
        viewModel.appendFunction(ScientificFunctionType.sin);
        mockEvaluator.resultToReturn = 0.5;
        viewModel.appendNumber('3');
        expect(mockEvaluator.lastExpression, 'sin(3)');
      });

      test('asin( é diferente de sin(', () {
        viewModel.appendFunction(ScientificFunctionType.asin);
        expect(viewModel.expressionDisplay, 'asin(');
      });
    });

    group('appendFunction — pós-fixos', () {
      test('fatorial aplica direto ao número digitado', () {
        mockEvaluator.resultToReturn = 120;
        viewModel.appendNumber('5');
        viewModel.appendFunction(ScientificFunctionType.factorial);
        expect(viewModel.expressionDisplay, '5!');
      });

      test('quadrado', () {
        mockEvaluator.resultToReturn = 16;
        viewModel.appendNumber('4');
        viewModel.appendFunction(ScientificFunctionType.square);
        expect(viewModel.expressionDisplay, '4²');
      });
    });

    group('appendFunction — açúcar 10^x / e^x', () {
      test('10^x insere número 10 e o operador ^', () {
        mockEvaluator.resultToReturn = 1000;
        viewModel.appendFunction(ScientificFunctionType.exp10);
        viewModel.appendNumber('3');
        expect(viewModel.expressionDisplay, '10 ^ 3');
      });

      test('e^x insere a constante e e o operador ^', () {
        mockEvaluator.resultToReturn = 1;
        viewModel.appendFunction(ScientificFunctionType.expE);
        viewModel.appendNumber('0');
        expect(viewModel.expressionDisplay, 'e ^ 0');
      });
    });

    group('appendFunction — SHIFT auto-reset', () {
      test(
        'toque momentâneo desliga sozinho após função com variante SHIFT',
        () {
          viewModel.toggleShift();
          expect(viewModel.isShiftActive, true);
          viewModel.appendFunction(ScientificFunctionType.asin);
          expect(viewModel.isShiftActive, false);
        },
      );

      test('lockShift mantém isShiftActive ligado entre múltiplas funções', () {
        viewModel.lockShift();
        expect(viewModel.isShiftActive, true);
        expect(viewModel.isShiftLocked, true);
        viewModel.appendFunction(ScientificFunctionType.asin);
        expect(viewModel.isShiftActive, true);
        viewModel.appendFunction(ScientificFunctionType.acos);
        expect(viewModel.isShiftActive, true);
      });
    });

    group('appendConstant', () {
      test('π isolado', () {
        mockEvaluator.resultToReturn = 3.14;
        viewModel.appendConstant('π');
        expect(viewModel.expressionDisplay, 'π');
      });

      test('número seguido de constante insere × na exibição', () {
        mockEvaluator.resultToReturn = 6.28;
        viewModel.appendNumber('2');
        viewModel.appendConstant('π');
        expect(viewModel.expressionDisplay, '2 × π');
      });
    });

    group('setBinaryOperator — sinal unário', () {
      test('- no início vira sinal unário, não operador binário', () {
        viewModel.setBinaryOperator('-');
        viewModel.appendNumber('3');
        expect(viewModel.expressionDisplay, '-3');
      });

      test('- depois de um número é subtração binária', () {
        mockEvaluator.resultToReturn = -2;
        viewModel.appendNumber('3');
        viewModel.setBinaryOperator('-');
        viewModel.appendNumber('5');
        expect(viewModel.expressionDisplay, '3 - 5');
      });

      test('- depois de um pós-fixo é subtração binária', () {
        viewModel.appendNumber('3');
        viewModel.appendFunction(ScientificFunctionType.factorial);
        mockEvaluator.resultToReturn = 1;
        viewModel.setBinaryOperator('-');
        viewModel.appendNumber('5');
        expect(viewModel.expressionDisplay, '3! - 5');
      });

      test('--3 encadeia dois sinais unários', () {
        viewModel.setBinaryOperator('-');
        viewModel.setBinaryOperator('-');
        viewModel.appendNumber('3');
        expect(viewModel.expressionDisplay, '--3');
      });
    });

    group('setBinaryOperator — xʸ e nPr desligam SHIFT quando não travado', () {
      test('xʸ (^) desliga SHIFT momentâneo após uso', () {
        viewModel.toggleShift();
        viewModel.appendNumber('2');
        viewModel.setBinaryOperator('^');
        expect(viewModel.isShiftActive, false);
      });

      test('nPr (P) desliga SHIFT momentâneo após uso', () {
        viewModel.toggleShift();
        viewModel.appendNumber('5');
        viewModel.setBinaryOperator('P');
        expect(viewModel.isShiftActive, false);
      });

      test('+ não mexe no SHIFT', () {
        viewModel.toggleShift();
        viewModel.appendNumber('2');
        viewModel.setBinaryOperator('+');
        expect(viewModel.isShiftActive, true);
      });
    });

    group('calculateResult', () {
      test('sucesso: mostra resultado formatado e reseta a expressão', () {
        mockEvaluator.resultToReturn = 5;
        viewModel.appendNumber('2');
        viewModel.setBinaryOperator('+');
        viewModel.appendNumber('3');
        viewModel.calculateResult();
        expect(viewModel.resultDisplay, '5');
        expect(viewModel.expressionDisplay, '');
      });

      test('resultado vira ponto de partida para o próximo cálculo', () {
        mockEvaluator.resultToReturn = 5;
        viewModel.appendNumber('2');
        viewModel.setBinaryOperator('+');
        viewModel.appendNumber('3');
        viewModel.calculateResult();

        mockEvaluator.resultToReturn = 15;
        viewModel.setBinaryOperator('×');
        viewModel.appendNumber('3');
        expect(mockEvaluator.lastExpression, '5 × 3');
      });

      test(
        'dígito digitado logo após = começa um número novo em vez de grudar no resultado anterior',
        () {
          mockEvaluator.resultToReturn = 5;
          viewModel.appendNumber('2');
          viewModel.setBinaryOperator('+');
          viewModel.appendNumber('3');
          viewModel.calculateResult();
          expect(viewModel.resultDisplay, '5');

          mockEvaluator.resultToReturn = 7;
          viewModel.appendNumber('7');
          expect(mockEvaluator.lastExpression, '7');
        },
      );

      test(
        'decimal digitado logo após = começa um número novo (0,) em vez de anexar ao resultado anterior',
        () {
          mockEvaluator.resultToReturn = 5;
          viewModel.appendNumber('2');
          viewModel.setBinaryOperator('+');
          viewModel.appendNumber('3');
          viewModel.calculateResult();

          mockEvaluator.resultToReturn = 0.5;
          viewModel.appendDecimal();
          viewModel.appendNumber('5');
          expect(mockEvaluator.lastExpression, '0,5');
        },
      );

      test(
        'backspace editando o resultado herdado permite continuar digitando por cima sem resetar',
        () {
          mockEvaluator.resultToReturn = 15;
          viewModel.appendNumber('1');
          viewModel.appendNumber('5');
          viewModel.setBinaryOperator('+');
          viewModel.appendNumber('0');
          viewModel.calculateResult();
          expect(viewModel.resultDisplay, '15');

          viewModel.backspace();
          mockEvaluator.resultToReturn = 12;
          viewModel.appendNumber('2');
          expect(mockEvaluator.lastExpression, '12');
        },
      );

      test(
        'erro: liga hasError, zera o resultDisplay e preserva a expressão para correção',
        () {
          mockEvaluator.exceptionToThrow = const ScientificCalculationException(
            ScientificErrorType.divisionByZero,
          );
          viewModel.appendNumber('5');
          viewModel.setBinaryOperator('÷');
          viewModel.appendNumber('0');
          viewModel.calculateResult();
          expect(viewModel.hasError, true);
          expect(
            viewModel.state.errorType,
            ScientificErrorType.divisionByZero,
          );
          expect(viewModel.resultDisplay, '0');
          expect(viewModel.expressionDisplay, '5 ÷ 0');
        },
      );

      test('erro: backspace limpa o erro e remove o último elemento', () {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.divisionByZero,
        );
        viewModel.appendNumber('5');
        viewModel.setBinaryOperator('÷');
        viewModel.appendNumber('0');
        viewModel.calculateResult();

        mockEvaluator.exceptionToThrow = null;
        mockEvaluator.resultToReturn = 5;
        viewModel.backspace();

        expect(viewModel.hasError, false);
        expect(viewModel.state.errorType, isNull);
        expect(viewModel.expressionDisplay, '5 ÷');
      });

      test('erro: dígito digitado depois descarta a expressão com erro', () {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.divisionByZero,
        );
        viewModel.appendNumber('5');
        viewModel.setBinaryOperator('÷');
        viewModel.appendNumber('0');
        viewModel.calculateResult();

        mockEvaluator.exceptionToThrow = null;
        mockEvaluator.resultToReturn = 7;
        viewModel.appendNumber('7');

        expect(viewModel.hasError, false);
        expect(viewModel.expressionDisplay, '');
      });

      test('= sem nada digitado não faz nada', () {
        viewModel.calculateResult();
        expect(mockEvaluator.callCount, 0);
        expect(viewModel.resultDisplay, '0');
      });

      test('= em estado de erro não faz nada', () {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.syntaxError,
        );
        viewModel.appendNumber('1');
        viewModel.calculateResult();
        final callsAfterError = mockEvaluator.callCount;
        viewModel.calculateResult();
        expect(mockEvaluator.callCount, callsAfterError);
      });
    });

    group('backspace', () {
      test('remove um caractere de currentInput em digitação', () {
        mockEvaluator.resultToReturn = 12;
        viewModel.appendNumber('1');
        viewModel.appendNumber('2');
        viewModel.appendNumber('3');
        viewModel.backspace();
        expect(viewModel.resultDisplay, '12');
      });

      test('remove o último token quando currentInput já está resetado', () {
        mockEvaluator.resultToReturn = 5;
        viewModel.appendNumber('5');
        viewModel.setBinaryOperator('+');
        viewModel.backspace();
        expect(viewModel.expressionDisplay, '5');
      });

      test(
        'remove o par unaryFunction + openParen de uma função recém-aberta',
        () {
          viewModel.appendFunction(ScientificFunctionType.sin);
          expect(viewModel.expressionDisplay, 'sin(');
          viewModel.backspace();
          expect(viewModel.expressionDisplay, '');
        },
      );

      test('não remove o par se já houver conteúdo dentro dos parênteses', () {
        viewModel.appendFunction(ScientificFunctionType.sin);
        mockEvaluator.resultToReturn = 0;
        viewModel.appendNumber('3');
        viewModel.backspace();
        expect(viewModel.expressionDisplay, 'sin(');
      });

      test('backspace em estado inicial não faz nada', () {
        viewModel.backspace();
        expect(viewModel.expressionDisplay, '');
      });

      test(
        'apagar o único dígito digitado volta resultDisplay para 0',
        () {
          mockEvaluator.resultToReturn = 7;
          viewModel.appendNumber('7');
          expect(viewModel.resultDisplay, '7');
          viewModel.backspace();
          expect(viewModel.resultDisplay, '0');
        },
      );

      test(
        'apagar o último token restante volta resultDisplay para 0',
        () {
          mockEvaluator.resultToReturn = 5;
          viewModel.appendNumber('5');
          viewModel.setBinaryOperator('+');
          viewModel.backspace();
          expect(viewModel.expressionDisplay, '5');
          expect(viewModel.resultDisplay, '5');
          viewModel.backspace();
          expect(viewModel.expressionDisplay, '');
          expect(viewModel.resultDisplay, '0');
        },
      );
    });

    group('clearAll', () {
      test(
        'limpa a expressão mas preserva memória, ângulo e SHIFT travado',
        () {
          mockEvaluator.resultToReturn = 7;
          viewModel.appendNumber('7');
          viewModel.memoryAdd();
          viewModel.toggleAngleMode();
          viewModel.lockShift();

          viewModel.appendNumber('9');
          viewModel.clearAll();

          expect(viewModel.expressionDisplay, '');
          expect(viewModel.state.hasMemoryValue, true);
          expect(viewModel.state.memoryValue, 7);
          expect(viewModel.angleMode, AngleMode.rad);
          expect(viewModel.isShiftLocked, true);
        },
      );
    });

    group('Memória', () {
      test('M+ soma o último resultDisplay válido à memória', () {
        mockEvaluator.resultToReturn = 5;
        viewModel.appendNumber('5');
        viewModel.memoryAdd();
        expect(viewModel.state.hasMemoryValue, true);
        expect(viewModel.state.memoryValue, 5);
      });

      test('M- subtrai o último resultDisplay válido da memória', () {
        mockEvaluator.resultToReturn = 10;
        viewModel.appendNumber('1');
        viewModel.appendNumber('0');
        viewModel.memoryAdd();

        mockEvaluator.resultToReturn = 4;
        viewModel.clearAll();
        viewModel.appendNumber('4');
        viewModel.memorySubtract();

        expect(viewModel.state.memoryValue, 6);
      });

      test('M+ sem expressão válida é ignorado', () {
        viewModel.memoryAdd();
        expect(viewModel.state.hasMemoryValue, false);
      });

      test('MC zera a memória sem alterar a expressão em edição', () {
        mockEvaluator.resultToReturn = 5;
        viewModel.appendNumber('5');
        viewModel.memoryAdd();
        viewModel.clearAll();

        mockEvaluator.resultToReturn = 9;
        viewModel.appendNumber('9');
        viewModel.memoryClear();
        expect(viewModel.state.hasMemoryValue, false);
        expect(viewModel.state.memoryValue, 0);
        expect(viewModel.resultDisplay, '9');
      });

      test('MR desabilitado (sem efeito) quando não há memória guardada', () {
        mockEvaluator.resultToReturn = 2;
        viewModel.appendNumber('2');
        viewModel.memoryRecall();
        expect(viewModel.resultDisplay, '2');
      });

      test('MR insere valor canônico, sem separador de milhar', () {
        mockEvaluator.resultToReturn = 1500;
        viewModel.appendNumber('1');
        viewModel.appendNumber('5');
        viewModel.appendNumber('0');
        viewModel.appendNumber('0');
        viewModel.memoryAdd();

        viewModel.clearAll();
        mockEvaluator.resultToReturn = 1501;
        viewModel.setBinaryOperator('+');
        viewModel.appendNumber('1');
        viewModel.memoryRecall();
        expect(mockEvaluator.lastExpression, contains('1500'));
        expect(mockEvaluator.lastExpression, isNot(contains('1.500')));
      });

      test(
        'MR depois de um número já completo produz multiplicação implícita',
        () {
          mockEvaluator.resultToReturn = 5;
          viewModel.appendNumber('5');
          viewModel.memoryAdd();

          viewModel.clearAll();
          viewModel.appendNumber('2');
          mockEvaluator.resultToReturn = 10;
          viewModel.memoryRecall();
          expect(viewModel.expressionDisplay, '2 × 5');
        },
      );
    });

    group('Preview em tempo real', () {
      test(
        'erro no preview limpa o valor, sem propagar exceção',
        () {
          mockEvaluator.resultToReturn = 5;
          viewModel.appendNumber('5');
          expect(viewModel.resultDisplay, '5');

          mockEvaluator.exceptionToThrow = const ScientificCalculationException(
            ScientificErrorType.syntaxError,
          );
          viewModel.setBinaryOperator('+');
          viewModel.appendNumber('3');
          expect(viewModel.resultDisplay, '');
          expect(viewModel.hasError, false);
        },
      );

      test(
        'guarda: não avalia enquanto espera operando após operador binário',
        () {
          mockEvaluator.resultToReturn = 5;
          viewModel.appendNumber('5');
          final callsBefore = mockEvaluator.callCount;
          viewModel.setBinaryOperator('+');
          expect(mockEvaluator.callCount, callsBefore);
        },
      );

      test('guarda: não avalia logo após sinal unário', () {
        viewModel.setBinaryOperator('-');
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
          final persisted = await mockHistoryRepository.load();
          return persisted.value.map((entry) => entry.expression).toList();
        }

        List<String> visibleExpressions() =>
            viewModel.history.map((entry) => entry.expression).toList();

        Future<void> calculateOnePlusTwo() async {
          mockEvaluator.resultToReturn = 3;
          viewModel.appendNumber('1');
          viewModel.setBinaryOperator('+');
          viewModel.appendNumber('2');
          await viewModel.calculateResult();
        }

        late Completer<void> loadGate;

        setUp(() async {
          await mockHistoryRepository.save([
            savedEntry('recente'),
            savedEntry('antiga'),
          ]);
          loadGate = Completer<void>();
          mockHistoryRepository.loadGate = loadGate;
        });

        test(
          'cálculo feito antes de terminar fica à frente e é salvo',
          () async {
            final loading = viewModel.loadHistory();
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
          await mockHistoryRepository.save([
            for (var index = 0; index < HistoryLimits.maxItems; index++)
              savedEntry('item $index'),
          ]);

          final loading = viewModel.loadHistory();
          await calculateOnePlusTwo();
          loadGate.complete();
          await loading;

          expect(viewModel.history, hasLength(HistoryLimits.maxItems));
          expect(visibleExpressions().first, '1 + 2');
        });

        test('limpar antes de terminar não traz os itens de volta', () async {
          final loading = viewModel.loadHistory();
          await viewModel.clearHistory();
          await mockHistoryRepository.save([
            savedEntry('lida'),
          ]);
          loadGate.complete();
          await loading;

          expect(viewModel.history, isEmpty);
        });

        test('falha ao carregar preserva o cálculo novo', () async {
          final loading = viewModel.loadHistory();
          await calculateOnePlusTwo();
          mockHistoryRepository.shouldFail = true;
          loadGate.complete();
          await loading;

          expect(visibleExpressions(), ['1 + 2']);
        });

        test('recarregar não duplica itens', () async {
          loadGate.complete();
          await viewModel.loadHistory();
          await calculateOnePlusTwo();
          await viewModel.loadHistory();

          expect(visibleExpressions(), ['1 + 2', 'recente', 'antiga']);
        });

        test('sair da tela antes de terminar salva sem notificar', () async {
          final disposedViewModel = ScientificCalculatorViewModel(
            evaluator: mockEvaluator,
            logger: mockLogger,
            historyRepository: mockHistoryRepository,
            clipboard: mockClipboard,
          );
          viewModel = disposedViewModel;
          final loading = disposedViewModel.loadHistory();
          await calculateOnePlusTwo();
          disposedViewModel.dispose();
          viewModel = ScientificCalculatorViewModel(
            evaluator: mockEvaluator,
            logger: mockLogger,
            historyRepository: mockHistoryRepository,
            clipboard: mockClipboard,
          );
          loadGate.complete();

          await expectLater(loading, completes);
          expect(await persistedExpressions(), ['1 + 2', 'recente', 'antiga']);
        });
      });

      test('loadHistory popula o histórico a partir do storage', () async {
        await mockHistoryRepository.save([
          CalculationHistory(
            expression: '2 + 2',
            result: '4',
            timestamp: DateTime.now().toUtc(),
          ),
        ]);

        await viewModel.loadHistory();

        expect(viewModel.history.length, 1);
        expect(viewModel.history.first.expression, '2 + 2');
      });

      test(
        'calculateResult com sucesso adiciona uma entrada ao histórico e persiste',
        () async {
          mockEvaluator.resultToReturn = 5;
          viewModel.appendNumber('2');
          viewModel.setBinaryOperator('+');
          viewModel.appendNumber('3');
          await viewModel.calculateResult();

          expect(viewModel.history.length, 1);
          expect(viewModel.history.first.result, '5');

          final persisted = await mockHistoryRepository.load();
          expect(persisted.value.length, 1);
        },
      );

      test('calculateResult com erro não adiciona ao histórico', () async {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.syntaxError,
        );
        viewModel.appendNumber('2');
        viewModel.setBinaryOperator('+');
        viewModel.appendNumber('3');
        await viewModel.calculateResult();

        expect(viewModel.history, isEmpty);
      });

      test(
        'clearHistory esvazia o histórico em memória e persiste a limpeza',
        () async {
          mockEvaluator.resultToReturn = 5;
          viewModel.appendNumber('2');
          viewModel.setBinaryOperator('+');
          viewModel.appendNumber('3');
          await viewModel.calculateResult();
          expect(viewModel.history.length, 1);

          await viewModel.clearHistory();

          expect(viewModel.history, isEmpty);
        },
      );

      test('useHistoryResult carrega o resultado de volta para edição', () {
        final item = CalculationHistory(
          expression: '3 × 4',
          result: '12',
          timestamp: DateTime.now().toUtc(),
        );
        viewModel.useHistoryResult(item);

        expect(viewModel.resultDisplay, '12');
        expect(viewModel.hasError, false);
      });
    });

    group('Copiar e Colar', () {
      test('falha da área de transferência não derruba a tela', () async {
        mockClipboard.shouldFail = true;
        viewModel.appendNumber('7');

        expect(await viewModel.copyToClipboard(), isFalse);
        expect(await viewModel.pasteFromClipboard(), PasteResult.invalidFormat);
      });

      test(
        'deve copiar o resultado atual para a área de transferência',
        () async {
          mockEvaluator.resultToReturn = 8;
          viewModel.appendNumber('8');

          final success = await viewModel.copyToClipboard();
          expect(success, isTrue);
          expect(mockClipboard.text, '8');
        },
      );

      test('não deve copiar quando em estado de erro', () async {
        mockEvaluator.exceptionToThrow = const ScientificCalculationException(
          ScientificErrorType.divisionByZero,
        );
        viewModel.appendNumber('5');
        viewModel.setBinaryOperator('÷');
        viewModel.appendNumber('0');
        await viewModel.calculateResult();
        expect(viewModel.hasError, isTrue);

        final success = await viewModel.copyToClipboard();
        expect(success, isFalse);
      });

      test('deve colar número válido do clipboard', () async {
        mockEvaluator.resultToReturn = 456;
        mockClipboard.text = '456';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(viewModel.resultDisplay, '456');
      });

      test('deve colar número com vírgula decimal', () async {
        mockEvaluator.resultToReturn = 3.14;
        mockClipboard.text = '3,14';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(viewModel.resultDisplay, '3,14');
      });

      test('deve continuar a expressão existente ao colar', () async {
        mockEvaluator.resultToReturn = 5;
        viewModel.appendNumber('5');
        viewModel.setBinaryOperator('+');

        mockEvaluator.resultToReturn = 8;
        mockClipboard.text = '3';
        final result = await viewModel.pasteFromClipboard();

        expect(result, PasteResult.success);
        expect(viewModel.expressionDisplay, '5 + 3');
      });

      test('deve rejeitar texto não numérico ao colar', () async {
        mockClipboard.text = 'abc';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.invalidFormat);
      });

      test('deve rejeitar clipboard vazio', () async {
        mockClipboard.text = '';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.emptyClipboard);
      });

      test('deve aceitar número grande ao colar', () async {
        mockClipboard.text = '1e20';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(viewModel.state.currentInput, '100000000000000000000');
      });

      test('deve rejeitar número não finito ao colar', () async {
        mockClipboard.text = '1e999';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.invalidFormat);
      });

      test('deve recusar ponto ambíguo sem alterar a expressão', () async {
        mockClipboard.text = '3.141';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.ambiguousFormat);
        expect(viewModel.state.currentInput, isEmpty);
      });

      test('valor copiado do visor pode ser colado de volta', () async {
        mockEvaluator.resultToReturn = 1250;
        mockClipboard.text = '1250';
        await viewModel.pasteFromClipboard();
        expect(viewModel.resultDisplay, '1.250');

        await viewModel.copyToClipboard();
        expect(mockClipboard.text, '1250');

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(viewModel.resultDisplay, '1.250');
      });

      test('deve copiar zero no estado inicial', () async {
        final success = await viewModel.copyToClipboard();
        expect(success, isTrue);
        expect(mockClipboard.text, '0');
      });

      test('deve colar decimal com ponto iniciado por zero', () async {
        mockClipboard.text = '0.123';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(viewModel.state.currentInput, '0,123');
      });
    });

    group('com avaliador real', () {
      late ScientificCalculatorViewModel realViewModel;

      void typeNumber(String digits) {
        for (final character in digits.split('')) {
          if (character == ',') {
            realViewModel.appendDecimal();
          } else {
            realViewModel.appendNumber(character);
          }
        }
      }

      setUp(() {
        realViewModel = ScientificCalculatorViewModel(
          logger: mockLogger,
          historyRepository: mockHistoryRepository,
          clipboard: mockClipboard,
        );
      });

      group('porcentagem', () {
        test('após + usa a porcentagem do total acumulado', () {
          typeNumber('200');
          realViewModel.setBinaryOperator('+');
          typeNumber('10');
          realViewModel.calculatePercentage();

          expect(realViewModel.expressionDisplay, '200 + 20');
          expect(realViewModel.resultDisplay, '220');
        });

        test('após - usa a porcentagem do total acumulado', () {
          typeNumber('100');
          realViewModel.setBinaryOperator('-');
          typeNumber('10');
          realViewModel.calculatePercentage();

          expect(realViewModel.expressionDisplay, '100 - 10');
        });

        test('após × divide o valor por 100', () {
          typeNumber('200');
          realViewModel.setBinaryOperator('×');
          typeNumber('10');
          realViewModel.calculatePercentage();

          expect(realViewModel.expressionDisplay, '200 × 0,1');
          expect(realViewModel.resultDisplay, '20');
        });

        test('após ÷ divide o valor por 100', () {
          typeNumber('50');
          realViewModel.setBinaryOperator('÷');
          typeNumber('50');
          realViewModel.calculatePercentage();

          expect(realViewModel.expressionDisplay, '50 ÷ 0,5');
        });

        test('usa o total de toda a expressão anterior', () {
          typeNumber('2');
          realViewModel.setBinaryOperator('×');
          typeNumber('3');
          realViewModel.setBinaryOperator('+');
          typeNumber('10');
          realViewModel.calculatePercentage();

          expect(realViewModel.expressionDisplay, '2 × 3 + 0,6');
        });
      });

      group('fechamento automático de parênteses', () {
        test(
          '= fecha os parênteses abertos e grava a expressão completa',
          () async {
            realViewModel.appendFunction(ScientificFunctionType.sin);
            typeNumber('30');
            await realViewModel.calculateResult();

            expect(realViewModel.hasError, false);
            expect(realViewModel.resultDisplay, '0,5');
            expect(realViewModel.history.first.expression, 'sin(30)');
          },
        );

        test(
          'parêntese de fechamento sem abertura é ignorado',
          () async {
            typeNumber('5');
            realViewModel.closeParen();
            await realViewModel.calculateResult();

            expect(realViewModel.hasError, false);
            expect(realViewModel.resultDisplay, '5');
          },
        );
      });

      group('precisão numérica', () {
        test('0,1 + 0,2 - 0,3 resulta em 0', () async {
          typeNumber('0,1');
          realViewModel.setBinaryOperator('+');
          typeNumber('0,2');
          realViewModel.setBinaryOperator('-');
          typeNumber('0,3');
          await realViewModel.calculateResult();

          expect(realViewModel.resultDisplay, '0');
        });

        test('sin(180) em graus resulta em 0', () async {
          realViewModel.appendFunction(ScientificFunctionType.sin);
          typeNumber('180');
          await realViewModel.calculateResult();

          expect(realViewModel.resultDisplay, '0');
        });

        test('cos(90) em graus resulta em 0', () async {
          realViewModel.appendFunction(ScientificFunctionType.cos);
          typeNumber('90');
          await realViewModel.calculateResult();

          expect(realViewModel.resultDisplay, '0');
        });

        test('tan(90) em graus gera erro de domínio', () async {
          realViewModel.appendFunction(ScientificFunctionType.tan);
          typeNumber('90');
          await realViewModel.calculateResult();

          expect(realViewModel.hasError, true);
          expect(
            realViewModel.state.errorType,
            ScientificErrorType.domainError,
          );
        });

        test('18! é calculado e exibido em notação científica', () async {
          typeNumber('18');
          realViewModel.appendFunction(ScientificFunctionType.factorial);
          await realViewModel.calculateResult();

          expect(realViewModel.hasError, false);
          expect(realViewModel.resultDisplay, '6,4024e15');
        });

        test('memória preserva a precisão completa do valor', () {
          typeNumber('1');
          realViewModel.setBinaryOperator('÷');
          typeNumber('3');
          realViewModel.memoryAdd();
          realViewModel.clearAll();
          realViewModel.memoryRecall();

          expect(realViewModel.expressionDisplay.length, greaterThan(10));
        });
      });

      group('entrada', () {
        test(
          'vírgula decimal sem dígitos antes do operador é aceita',
          () async {
            typeNumber('5,');
            realViewModel.setBinaryOperator('+');
            typeNumber('3');
            await realViewModel.calculateResult();

            expect(realViewModel.hasError, false);
            expect(realViewModel.resultDisplay, '8');
          },
        );

        test('cada toque notifica os listeners uma única vez', () {
          var notifyCount = 0;
          realViewModel.addListener(() => notifyCount++);

          realViewModel.appendNumber('5');

          expect(notifyCount, 1);
        });
      });

      group('correções da Etapa 5', () {
        Future<void> press(String keys) async {
          for (final key in keys.split('')) {
            switch (key) {
              case '+' || '-' || '×' || '÷' || '^' || 'P':
                realViewModel.setBinaryOperator(key);
              case '(':
                realViewModel.openParen();
              case ')':
                realViewModel.closeParen();
              case '²':
                realViewModel.appendFunction(ScientificFunctionType.square);
              case '=':
                await realViewModel.calculateResult();
              case '<':
                realViewModel.backspace();
              default:
                typeNumber(key);
            }
          }
        }

        void expectResult(String expected) {
          expect(realViewModel.hasError, isFalse);
          expect(realViewModel.resultDisplay, expected);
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
            expect(realViewModel.expressionDisplay, '');
            await press('+2=');
            expectResult('7');
          });

          test('não fecha mais parênteses do que os abertos', () async {
            await press('(5+1))');
            expect(realViewModel.expressionDisplay, '(5 + 1)');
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
          expect(realViewModel.state.currentInput, '9' * 15);
        });

        group('N06: potência de número negativo', () {
          test('eleva o resultado negativo inteiro', () async {
            await press('5-8=²');
            expect(realViewModel.expressionDisplay, '(-3)²');
            await press('=');
            expectResult('9');
          });

          test('eleva o valor negativo da memória', () async {
            await press('5-8=');
            realViewModel.memoryAdd();
            realViewModel.clearAll();
            realViewModel.memoryRecall();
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
            expect(realViewModel.resultDisplay, '');
            realViewModel.memoryAdd();
            expect(realViewModel.state.hasMemoryValue, isFalse);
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
            expect(await realViewModel.copyToClipboard(), isFalse);
          });

          test(
            'M+ guarda o valor exato visível com operador pendente',
            () async {
              await press('1÷3×');
              realViewModel.memoryAdd();
              expect(realViewModel.state.memoryValue, closeTo(1 / 3, 1e-14));
            },
          );

          test('M+ não guarda nada depois de = com erro', () async {
            await press('5÷0=');
            realViewModel.memoryAdd();
            expect(realViewModel.state.hasMemoryValue, isFalse);
          });
        });

        group('N09: histórico', () {
          test('não registra quando a expressão é só um número', () async {
            await press('5===');
            realViewModel.clearAll();
            await press('-7=');
            expect(realViewModel.history, isEmpty);
          });

          test('registra a multiplicação implícita com a memória', () async {
            await press('5');
            realViewModel.memoryAdd();
            realViewModel.clearAll();
            await press('2');
            realViewModel.memoryRecall();
            await press('=');
            expect(realViewModel.history.single.expression, '2 × 5');
          });

          test('= repetido após uma conta registra só a conta', () async {
            await press('2+3===');
            expect(realViewModel.history.single.expression, '2 + 3');
          });
        });
      });
    });
  });
}
