import 'dart:async';

import 'package:calculator_05122025/domain/constants/history_limits.dart';
import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/domain/enums/error_type.dart';
import 'package:calculator_05122025/domain/enums/operations_type.dart';
import 'package:calculator_05122025/presentation/calculator/calculator_view_model.dart';
import 'package:calculator_05122025/presentation/shared/clipboard/paste_result.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../mocks/mock_app_logger.dart';
import '../../mocks/mock_clipboard_gateway.dart';
import '../../mocks/mock_error_handler.dart';
import '../../mocks/mock_history_repository.dart';

void main() {
  late CalculatorViewModel viewModel;
  late MockHistoryRepository mockHistoryRepository;
  late MockClipboardGateway mockClipboard;
  late MockErrorHandler mockErrorHandler;
  late MockAppLogger mockLogger;

  setUp(() {
    mockHistoryRepository = MockHistoryRepository();
    mockClipboard = MockClipboardGateway();
    mockErrorHandler = MockErrorHandler();
    mockLogger = MockAppLogger();
    viewModel = CalculatorViewModel(
      historyRepository: mockHistoryRepository,
      clipboard: mockClipboard,
      errorHandler: mockErrorHandler,
      logger: mockLogger,
    );
  });

  group('CalculatorViewModel', () {
    group('Estado inicial', () {
      test('displayText deve ser "0" inicialmente', () {
        expect(viewModel.displayText, '0');
      });

      test('expressionDisplay deve ser vazio inicialmente', () {
        expect(viewModel.expressionDisplay, '');
      });
    });

    group('appendNumber', () {
      test('deve substituir 0 por número digitado', () {
        viewModel.appendNumber('5');
        expect(viewModel.displayText, '5');
      });

      test('deve concatenar números', () {
        viewModel.appendNumber('1');
        viewModel.appendNumber('2');
        viewModel.appendNumber('3');
        expect(viewModel.displayText, '123');
      });

      test('deve permitir múltiplos zeros após outro número', () {
        viewModel.appendNumber('1');
        viewModel.appendNumber('0');
        viewModel.appendNumber('0');
        expect(viewModel.displayText, '100');
      });
    });

    group('appendDecimal', () {
      test('deve adicionar vírgula ao número', () {
        viewModel.appendNumber('5');
        viewModel.appendDecimal();
        expect(viewModel.displayText, '5,');
      });

      test('não deve adicionar vírgula duplicada', () {
        viewModel.appendNumber('5');
        viewModel.appendDecimal();
        viewModel.appendDecimal();
        expect(viewModel.displayText, '5,');
      });

      test('deve adicionar "0," quando display está em 0', () {
        viewModel.appendDecimal();
        expect(viewModel.displayText, '0,');
      });
    });

    group('clearDisplay', () {
      test('deve resetar para estado inicial', () {
        viewModel.appendNumber('1');
        viewModel.appendNumber('2');
        viewModel.appendNumber('3');
        viewModel.clearDisplay();
        expect(viewModel.displayText, '0');
        expect(viewModel.expressionDisplay, '');
      });
    });

    group('backspace', () {
      test('deve remover último dígito', () {
        viewModel.appendNumber('1');
        viewModel.appendNumber('2');
        viewModel.appendNumber('3');
        viewModel.backspace();
        expect(viewModel.displayText, '12');
      });

      test('deve mostrar 0 quando apenas um dígito resta', () {
        viewModel.appendNumber('5');
        viewModel.backspace();
        expect(viewModel.displayText, '0');
      });
    });

    group('Operações aritméticas', () {
      test('deve realizar adição corretamente', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.addition);
        viewModel.appendNumber('3');
        viewModel.calculateResult();
        expect(viewModel.displayText, '8');
      });

      test('deve realizar subtração corretamente', () {
        viewModel.appendNumber('1');
        viewModel.appendNumber('0');
        viewModel.setOperationType(OperationsType.subtraction);
        viewModel.appendNumber('4');
        viewModel.calculateResult();
        expect(viewModel.displayText, '6');
      });

      test('deve realizar multiplicação corretamente', () {
        viewModel.appendNumber('6');
        viewModel.setOperationType(OperationsType.multiplication);
        viewModel.appendNumber('7');
        viewModel.calculateResult();
        expect(viewModel.displayText, '42');
      });

      test('deve realizar divisão corretamente', () {
        viewModel.appendNumber('2');
        viewModel.appendNumber('0');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('4');
        viewModel.calculateResult();
        expect(viewModel.displayText, '5');
      });

      test('deve mostrar erro na divisão por zero', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('0');
        viewModel.calculateResult();
        expect(viewModel.hasError, isTrue);
        expect(viewModel.state.errorType, ErrorType.divisionByZero);
      });

      test('deve mostrar expressão durante operação', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.addition);
        expect(viewModel.expressionDisplay, '5 +');
      });
    });

    group('calculatePercentage', () {
      test('deve calcular porcentagem simples', () {
        viewModel.appendNumber('5');
        viewModel.appendNumber('0');
        viewModel.calculatePercentage();
        expect(viewModel.displayText, '0,5');
      });

      test('deve calcular porcentagem em operação', () {
        viewModel.appendNumber('2');
        viewModel.appendNumber('0');
        viewModel.appendNumber('0');
        viewModel.setOperationType(OperationsType.addition);
        viewModel.appendNumber('1');
        viewModel.appendNumber('0');
        viewModel.calculatePercentage();
        expect(viewModel.displayText, '20');
      });
    });

    group('Operações encadeadas', () {
      test('deve realizar operações em sequência', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.addition);
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.multiplication);
        expect(viewModel.displayText, '10');
        viewModel.appendNumber('2');
        viewModel.calculateResult();
        expect(viewModel.displayText, '20');
      });
    });

    group('Números decimais', () {
      test('deve operar com números decimais', () {
        viewModel.appendNumber('2');
        viewModel.appendDecimal();
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.multiplication);
        viewModel.appendNumber('4');
        viewModel.calculateResult();
        expect(viewModel.displayText, '10');
      });

      test('deve formatar resultado decimal corretamente', () {
        viewModel.appendNumber('1');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('4');
        viewModel.calculateResult();
        expect(viewModel.displayText, '0,25');
      });
    });

    group('Notificações', () {
      test('deve notificar listeners ao mudar estado', () {
        int notifyCount = 0;
        viewModel.addListener(() => notifyCount++);

        viewModel.appendNumber('5');
        expect(notifyCount, 1);

        viewModel.setOperationType(OperationsType.addition);
        expect(notifyCount, 2);

        viewModel.appendNumber('3');
        expect(notifyCount, 3);

        viewModel.calculateResult();
        expect(notifyCount, 4);
      });

      test(
        'deve notificar listeners ao entrar em erro por operador encadeado',
        () {
          viewModel.appendNumber('5');
          viewModel.setOperationType(OperationsType.division);
          viewModel.appendNumber('0');

          int notifyCount = 0;
          viewModel.addListener(() => notifyCount++);
          viewModel.setOperationType(OperationsType.addition);

          expect(viewModel.hasError, isTrue);
          expect(notifyCount, greaterThan(0));
        },
      );

      test(
        'deve notificar listeners ao entrar em erro por overflow em porcentagem',
        () {
          viewModel.appendNumber('9');
          for (int i = 0; i < 14; i++) {
            viewModel.appendNumber('9');
          }
          viewModel.setOperationType(OperationsType.addition);
          viewModel.appendNumber('9');
          for (int i = 0; i < 14; i++) {
            viewModel.appendNumber('9');
          }

          int notifyCount = 0;
          viewModel.addListener(() => notifyCount++);
          viewModel.calculatePercentage();

          expect(viewModel.hasError, isTrue);
          expect(notifyCount, greaterThan(0));
        },
      );
    });

    group('Limites de entrada', () {
      test('deve limitar número de dígitos (máximo 15)', () {
        for (int i = 0; i < 20; i++) {
          viewModel.appendNumber('9');
        }
        final digitsOnly = viewModel.displayText.replaceAll('.', '');
        expect(digitsOnly.length, lessThanOrEqualTo(15));
      });

      test('deve limitar casas decimais', () {
        viewModel.appendNumber('1');
        viewModel.appendDecimal();
        for (int i = 0; i < 15; i++) {
          viewModel.appendNumber('3');
        }
        final parts = viewModel.displayText.split(',');
        expect(parts.length, 2);
        final totalDigits =
            parts[0].replaceAll('.', '').length + parts[1].length;
        expect(totalDigits, lessThanOrEqualTo(15));
      });

      test('não deve permitir múltiplos zeros no início', () {
        viewModel.appendNumber('0');
        viewModel.appendNumber('0');
        viewModel.appendNumber('0');
        expect(viewModel.displayText, '0');
      });

      test('deve permitir zero após vírgula', () {
        viewModel.appendDecimal();
        viewModel.appendNumber('0');
        viewModel.appendNumber('0');
        viewModel.appendNumber('5');
        expect(viewModel.displayText, '0,005');
      });
    });

    group('Comportamento após erro', () {
      test('deve limpar erro ao digitar novo número', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('0');
        viewModel.calculateResult();
        expect(viewModel.hasError, isTrue);

        viewModel.appendNumber('7');
        expect(viewModel.displayText, '7');
      });

      test('deve limpar erro ao adicionar decimal', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('0');
        viewModel.calculateResult();
        expect(viewModel.hasError, isTrue);

        viewModel.appendDecimal();
        expect(viewModel.displayText, '0,');
      });

      test('deve limpar erro ao definir operação', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('0');
        viewModel.calculateResult();
        expect(viewModel.hasError, isTrue);

        viewModel.setOperationType(OperationsType.addition);
        expect(viewModel.displayText, '0');
        expect(viewModel.expressionDisplay, '0 +');
      });

      test('deve limpar erro ao pressionar backspace', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('0');
        viewModel.calculateResult();
        expect(viewModel.hasError, isTrue);

        viewModel.backspace();
        expect(viewModel.displayText, '0');
        expect(viewModel.expressionDisplay, '');
      });

      test('não deve calcular porcentagem em estado de erro', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('0');
        viewModel.calculateResult();
        expect(viewModel.hasError, isTrue);

        viewModel.calculatePercentage();
        expect(viewModel.hasError, isTrue);
      });
    });

    group('Casos especiais de operação', () {
      test('não deve fazer nada ao pressionar = sem operação pendente', () {
        viewModel.appendNumber('5');
        viewModel.calculateResult();
        expect(viewModel.displayText, '5');
      });

      test('deve manter resultado ao pressionar = múltiplas vezes', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.addition);
        viewModel.appendNumber('3');
        viewModel.calculateResult();
        expect(viewModel.displayText, '8');

        viewModel.calculateResult();
        expect(viewModel.displayText, '8');
      });

      test('deve permitir mudar operador antes de digitar segundo número', () {
        viewModel.appendNumber('1');
        viewModel.appendNumber('0');
        viewModel.setOperationType(OperationsType.addition);
        expect(viewModel.expressionDisplay, '10 +');

        viewModel.setOperationType(OperationsType.subtraction);
        expect(viewModel.expressionDisplay, '10 -');

        viewModel.appendNumber('3');
        viewModel.calculateResult();
        expect(viewModel.displayText, '7');
      });

      test('deve calcular 0 dividido por número', () {
        viewModel.appendNumber('0');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('5');
        viewModel.calculateResult();
        expect(viewModel.displayText, '0');
      });

      test('deve calcular resultado negativo', () {
        viewModel.appendNumber('3');
        viewModel.setOperationType(OperationsType.subtraction);
        viewModel.appendNumber('1');
        viewModel.appendNumber('0');
        viewModel.calculateResult();
        expect(viewModel.displayText, '-7');
      });

      test('deve multiplicar por zero', () {
        viewModel.appendNumber('9');
        viewModel.appendNumber('9');
        viewModel.appendNumber('9');
        viewModel.setOperationType(OperationsType.multiplication);
        viewModel.appendNumber('0');
        viewModel.calculateResult();
        expect(viewModel.displayText, '0');
      });

      test('deve calcular operação encadeada que resulta em erro', () {
        viewModel.appendNumber('1');
        viewModel.setOperationType(OperationsType.subtraction);
        viewModel.appendNumber('1');
        viewModel.setOperationType(OperationsType.division);
        viewModel.clearDisplay();
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.addition);
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.division);
        expect(viewModel.displayText, '10');
        viewModel.appendNumber('0');
        viewModel.calculateResult();
        expect(viewModel.hasError, isTrue);
      });
    });

    group('Casos de borda de entrada', () {
      test('backspace quando display já é 0 deve manter 0', () {
        expect(viewModel.displayText, '0');
        viewModel.backspace();
        expect(viewModel.displayText, '0');
      });

      test('múltiplos backspaces devem parar em 0', () {
        viewModel.appendNumber('1');
        viewModel.appendNumber('2');
        viewModel.backspace();
        viewModel.backspace();
        viewModel.backspace();
        viewModel.backspace();
        expect(viewModel.displayText, '0');
      });

      test('backspace deve remover vírgula', () {
        viewModel.appendNumber('5');
        viewModel.appendDecimal();
        expect(viewModel.displayText, '5,');
        viewModel.backspace();
        expect(viewModel.displayText, '5');
      });

      test('deve iniciar com 0, antes de vírgula quando display é 0', () {
        viewModel.appendDecimal();
        expect(viewModel.displayText, '0,');
      });

      test('deve resetar display ao digitar número após resultado', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.addition);
        viewModel.appendNumber('3');
        viewModel.calculateResult();
        expect(viewModel.displayText, '8');

        viewModel.appendNumber('2');
        expect(viewModel.displayText, '2');
      });

      test('deve continuar operação com resultado anterior', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.addition);
        viewModel.appendNumber('3');
        viewModel.calculateResult();
        expect(viewModel.displayText, '8');

        viewModel.setOperationType(OperationsType.multiplication);
        viewModel.appendNumber('2');
        viewModel.calculateResult();
        expect(viewModel.displayText, '16');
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
          viewModel.appendNumber('1');
          viewModel.setOperationType(OperationsType.addition);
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
          await mockHistoryRepository.save([savedEntry('lida')]);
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
          final disposedViewModel = CalculatorViewModel(
            historyRepository: mockHistoryRepository,
            clipboard: mockClipboard,
            errorHandler: mockErrorHandler,
            logger: mockLogger,
          );
          viewModel = disposedViewModel;
          final loading = disposedViewModel.loadHistory();
          await calculateOnePlusTwo();
          disposedViewModel.dispose();
          viewModel = CalculatorViewModel(
            historyRepository: mockHistoryRepository,
            clipboard: mockClipboard,
            errorHandler: mockErrorHandler,
            logger: mockLogger,
          );
          loadGate.complete();

          await expectLater(loading, completes);
          expect(await persistedExpressions(), ['1 + 2', 'recente', 'antiga']);
        });
      });

      test('deve carregar histórico vazio inicialmente', () async {
        await viewModel.loadHistory();
        expect(viewModel.history, isEmpty);
        expect(viewModel.isLoading, false);
        expect(viewModel.hasError, false);
      });

      test('deve adicionar cálculo ao histórico', () async {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.addition);
        viewModel.appendNumber('3');
        await viewModel.calculateResult();

        expect(viewModel.history, hasLength(1));
        expect(viewModel.history.first.expression, '5 + 3');
        expect(viewModel.history.first.result, '8');
      });

      test('deve limpar histórico', () async {
        viewModel.appendNumber('2');
        viewModel.setOperationType(OperationsType.multiplication);
        viewModel.appendNumber('3');
        await viewModel.calculateResult();
        expect(viewModel.history, hasLength(1));

        await viewModel.clearHistory();
        expect(viewModel.history, isEmpty);
      });

      test('deve usar resultado do histórico', () async {
        viewModel.appendNumber('1');
        viewModel.appendNumber('0');
        viewModel.setOperationType(OperationsType.addition);
        viewModel.appendNumber('5');
        await viewModel.calculateResult();
        expect(viewModel.history, hasLength(1));

        viewModel.clearDisplay();
        viewModel.useHistoryResult(viewModel.history.first);

        expect(viewModel.displayText, '15');
        expect(viewModel.expressionDisplay, '');
      });

      test('deve normalizar resultado em notação científica do histórico', () {
        final item = CalculationHistory(
          expression: '234500 × 1',
          result: '2,345e5',
          timestamp: DateTime.now().toUtc(),
        );
        viewModel.useHistoryResult(item);
        expect(viewModel.displayText, '234.500');
        expect(viewModel.hasError, false);
        expect(viewModel.expressionDisplay, '');
      });

      test('deve limpar estado de erro ao usar resultado do histórico', () {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('0');
        viewModel.calculateResult();
        expect(viewModel.hasError, true);

        final item = CalculationHistory(
          expression: '10 + 5',
          result: '15',
          timestamp: DateTime.now().toUtc(),
        );
        viewModel.useHistoryResult(item);

        expect(viewModel.displayText, '15');
        expect(viewModel.hasError, false);
      });

      test(
        'deve tratar erro ao carregar histórico sem colocar a calculadora em estado de erro',
        () async {
          mockHistoryRepository.shouldFail = true;
          await viewModel.loadHistory();

          expect(viewModel.history, isEmpty);
          expect(viewModel.hasError, false);
          expect(viewModel.isLoading, false);
        },
      );

      test(
        'deve continuar calculando normalmente após falha ao carregar histórico',
        () async {
          mockHistoryRepository.shouldFail = true;
          await viewModel.loadHistory();

          viewModel.appendNumber('2');
          viewModel.setOperationType(OperationsType.addition);
          viewModel.appendNumber('3');
          await viewModel.calculateResult();

          expect(viewModel.displayText, '5');
        },
      );

      test('não deve adicionar erro ao histórico', () async {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('0');
        await viewModel.calculateResult();

        expect(viewModel.history, isEmpty);
      });

      test('deve limitar histórico a maxHistoryItems itens', () async {
        for (int i = 0; i < HistoryLimits.maxItems + 5; i++) {
          viewModel.appendNumber('1');
          viewModel.setOperationType(OperationsType.addition);
          viewModel.appendNumber('1');
          await viewModel.calculateResult();
        }

        expect(viewModel.history.length, HistoryLimits.maxItems);
      });

      test(
        'deve remover o item mais antigo quando limite é excedido',
        () async {
          viewModel.appendNumber('1');
          viewModel.setOperationType(OperationsType.addition);
          viewModel.appendNumber('1');
          await viewModel.calculateResult();

          final firstExpression = viewModel.history.last.expression;

          for (int i = 0; i < HistoryLimits.maxItems; i++) {
            viewModel.appendNumber('2');
            viewModel.setOperationType(OperationsType.addition);
            viewModel.appendNumber('2');
            await viewModel.calculateResult();
          }

          expect(viewModel.history.length, HistoryLimits.maxItems);
          expect(
            viewModel.history.any((h) => h.expression == firstExpression),
            false,
          );
        },
      );
    });

    group('Overflow e validação', () {
      test('deve mostrar erro de overflow para números muito grandes', () {
        viewModel.appendNumber('1');
        for (int i = 0; i < 14; i++) {
          viewModel.appendNumber('0');
        }
        viewModel.setOperationType(OperationsType.multiplication);
        viewModel.appendNumber('1');
        viewModel.appendNumber('0');
        viewModel.appendNumber('0');
        viewModel.calculateResult();

        expect(viewModel.hasError, isTrue);
      });

      test('deve usar notação científica para números grandes permitidos', () {
        viewModel.appendNumber('1');
        for (int i = 0; i < 12; i++) {
          viewModel.appendNumber('0');
        }
        viewModel.setOperationType(OperationsType.multiplication);
        viewModel.appendNumber('1');
        viewModel.calculateResult();

        expect(viewModel.displayText.contains('e'), isTrue);
      });
    });

    group('Edge cases de porcentagem', () {
      test('porcentagem de 0 deve ser 0', () {
        expect(viewModel.displayText, '0');
        viewModel.calculatePercentage();
        expect(viewModel.displayText, '0');
      });

      test('porcentagem de 100 deve ser 1', () {
        viewModel.appendNumber('1');
        viewModel.appendNumber('0');
        viewModel.appendNumber('0');
        viewModel.calculatePercentage();
        expect(viewModel.displayText, '1');
      });

      test('porcentagem em operação de subtração', () {
        viewModel.appendNumber('2');
        viewModel.appendNumber('0');
        viewModel.appendNumber('0');
        viewModel.setOperationType(OperationsType.subtraction);
        viewModel.appendNumber('5');
        viewModel.appendNumber('0');
        viewModel.calculatePercentage();
        expect(viewModel.displayText, '100');
      });

      test('porcentagem decimal', () {
        viewModel.appendNumber('5');
        viewModel.appendNumber('0');
        viewModel.appendDecimal();
        viewModel.appendNumber('5');
        viewModel.calculatePercentage();
        expect(viewModel.displayText, '0,505');
      });
    });

    group('Operações com decimais edge cases', () {
      test('deve calcular divisão com resultado decimal longo', () {
        viewModel.appendNumber('1');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('3');
        viewModel.calculateResult();

        expect(viewModel.displayText.contains(','), isTrue);
        final parts = viewModel.displayText.split(',');
        expect(parts[1].length, lessThanOrEqualTo(8));
      });

      test('deve remover zeros desnecessários do resultado', () {
        viewModel.appendNumber('2');
        viewModel.appendDecimal();
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.multiplication);
        viewModel.appendNumber('2');
        viewModel.calculateResult();

        expect(viewModel.displayText, '5');
      });

      test('deve manter precisão em operações decimais', () {
        viewModel.appendNumber('0');
        viewModel.appendDecimal();
        viewModel.appendNumber('1');
        viewModel.setOperationType(OperationsType.addition);
        viewModel.appendNumber('0');
        viewModel.appendDecimal();
        viewModel.appendNumber('2');
        viewModel.calculateResult();

        expect(viewModel.displayText, '0,3');
      });
    });

    group('Copiar e Colar', () {
      test('falha da área de transferência não derruba a tela', () async {
        mockClipboard.shouldFail = true;
        viewModel.appendNumber('7');

        expect(await viewModel.copyToClipboard(), isFalse);
        expect(await viewModel.pasteFromClipboard(), PasteResult.invalidFormat);
      });

      test('deve copiar valor do display para clipboard', () async {
        viewModel.appendNumber('1');
        viewModel.appendNumber('2');
        viewModel.appendNumber('3');

        final success = await viewModel.copyToClipboard();
        expect(success, isTrue);
        expect(mockClipboard.text, '123');
      });

      test('não deve copiar quando em estado de erro', () async {
        viewModel.appendNumber('5');
        viewModel.setOperationType(OperationsType.division);
        viewModel.appendNumber('0');
        await viewModel.calculateResult();
        expect(viewModel.hasError, isTrue);

        final success = await viewModel.copyToClipboard();
        expect(success, isFalse);
      });

      test('deve colar número válido do clipboard', () async {
        mockClipboard.text = '456';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(viewModel.displayText, '456');
      });

      test('deve colar número com vírgula decimal', () async {
        mockClipboard.text = '3,14';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(viewModel.displayText, '3,14');
      });

      test('deve colar número com milhar e vírgula decimal', () async {
        mockClipboard.text = '1.234,5';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.success);
        expect(viewModel.displayText, '1.234,5');
      });

      test('deve recusar ponto ambíguo sem alterar o visor', () async {
        viewModel.appendNumber('7');

        for (final ambiguousText in ['3.141', '1.234', ' -1.250 ']) {
          mockClipboard.text = ambiguousText;

          final result = await viewModel.pasteFromClipboard();
          expect(result, PasteResult.ambiguousFormat);
          expect(viewModel.displayText, '7');
        }
      });

      test('deve rejeitar texto não numérico ao colar', () async {
        mockClipboard.text = 'abc';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.invalidFormat);
        expect(viewModel.displayText, '0');
      });

      test('deve rejeitar clipboard vazio', () async {
        mockClipboard.text = '';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.emptyClipboard);
      });

      test('deve atualizar display após colar valor válido', () async {
        viewModel.appendNumber('9');
        viewModel.appendNumber('9');
        expect(viewModel.displayText, '99');

        mockClipboard.text = '42';
        final result = await viewModel.pasteFromClipboard();

        expect(result, PasteResult.success);
        expect(viewModel.displayText, '42');
      });

      test('deve rejeitar número fora dos limites ao colar', () async {
        mockClipboard.text = '9999999999999999';

        final result = await viewModel.pasteFromClipboard();
        expect(result, PasteResult.outOfRange);
      });

      test('deve copiar sem separador de milhares', () async {
        mockClipboard.text = '1250,5';
        await viewModel.pasteFromClipboard();
        expect(viewModel.displayText, '1.250,5');

        final success = await viewModel.copyToClipboard();
        expect(success, isTrue);
        expect(mockClipboard.text, '1250,5');
      });

      test('valor copiado do visor pode ser colado de volta', () async {
        mockClipboard.text = '1250';
        await viewModel.pasteFromClipboard();
        expect(viewModel.displayText, '1.250');

        await viewModel.copyToClipboard();
        viewModel.clearDisplay();
        final result = await viewModel.pasteFromClipboard();

        expect(result, PasteResult.success);
        expect(viewModel.displayText, '1.250');
      });
    });

    group('porcentagem conforme o operador pendente', () {
      void typeOperation(
        String first,
        OperationsType operation,
        String second,
      ) {
        for (final digit in first.split('')) {
          viewModel.appendNumber(digit);
        }
        viewModel.setOperationType(operation);
        for (final digit in second.split('')) {
          viewModel.appendNumber(digit);
        }
      }

      test('após + calcula a porcentagem do primeiro operando', () {
        typeOperation('200', OperationsType.addition, '10');
        viewModel.calculatePercentage();
        expect(viewModel.displayText, '20');
      });

      test('após - calcula a porcentagem do primeiro operando', () {
        typeOperation('200', OperationsType.subtraction, '10');
        viewModel.calculatePercentage();
        expect(viewModel.displayText, '20');
      });

      test('após × divide o valor atual por 100', () {
        typeOperation('200', OperationsType.multiplication, '10');
        viewModel.calculatePercentage();
        expect(viewModel.displayText, '0,1');
      });

      test('após ÷ divide o valor atual por 100', () {
        typeOperation('200', OperationsType.division, '50');
        viewModel.calculatePercentage();
        expect(viewModel.displayText, '0,5');
      });

      test('200 × 10% = 20', () async {
        typeOperation('200', OperationsType.multiplication, '10');
        viewModel.calculatePercentage();
        await viewModel.calculateResult();
        expect(viewModel.displayText, '20');
      });

      test('200 + 10% = 220', () async {
        typeOperation('200', OperationsType.addition, '10');
        viewModel.calculatePercentage();
        await viewModel.calculateResult();
        expect(viewModel.displayText, '220');
      });
    });

    group('backspace sobre valores já calculados', () {
      test(
        'não altera um resultado formatado com separador de milhares',
        () async {
          for (final digit in '1000'.split('')) {
            viewModel.appendNumber(digit);
          }
          viewModel.setOperationType(OperationsType.addition);
          for (final digit in '234'.split('')) {
            viewModel.appendNumber(digit);
          }
          await viewModel.calculateResult();
          expect(viewModel.displayText, '1.234');

          viewModel.backspace();

          expect(viewModel.displayText, '1.234');
        },
      );

      test(
        'não altera o primeiro operando exibido após escolher o operador',
        () {
          viewModel.appendNumber('4');
          viewModel.appendNumber('2');
          viewModel.setOperationType(OperationsType.addition);

          viewModel.backspace();

          expect(viewModel.displayText, '42');
        },
      );

      test('volta a editar normalmente após digitar um novo número', () async {
        for (final digit in '1000'.split('')) {
          viewModel.appendNumber(digit);
        }
        viewModel.setOperationType(OperationsType.addition);
        viewModel.appendNumber('1');
        await viewModel.calculateResult();

        viewModel.appendNumber('7');
        viewModel.appendNumber('5');
        viewModel.backspace();

        expect(viewModel.displayText, '7');
      });
    });

    group('valor exato, colagem e recuperação de erro', () {
      Future<void> press(String keys) async {
        for (final key in keys.split('')) {
          switch (key) {
            case '+':
              viewModel.setOperationType(OperationsType.addition);
            case '-':
              viewModel.setOperationType(OperationsType.subtraction);
            case '*':
              viewModel.setOperationType(OperationsType.multiplication);
            case '/':
              viewModel.setOperationType(OperationsType.division);
            case '=':
              await viewModel.calculateResult();
            case ',':
              viewModel.appendDecimal();
            case '~':
              viewModel.toggleSign();
            case '%':
              viewModel.calculatePercentage();
            case '<':
              viewModel.backspace();
            default:
              viewModel.appendNumber(key);
          }
        }
      }

      Future<void> paste(String text) async {
        mockClipboard.text = text;
        expect(await viewModel.pasteFromClipboard(), PasteResult.success);
      }

      void expectNoError() {
        expect(viewModel.hasError, isFalse);
        expect(viewModel.state.errorType, isNull);
      }

      group('N01: sair do erro', () {
        setUp(() async {
          await press('5/0=');
          expect(viewModel.state.errorType, ErrorType.divisionByZero);
        });

        test('ao digitar um número', () async {
          await press('7');
          expectNoError();
          expect(viewModel.displayText, '7');
        });

        test('ao digitar a vírgula', () async {
          await press(',');
          expectNoError();
          expect(viewModel.displayText, '0,');
        });

        test('ao usar um resultado do histórico', () {
          viewModel.useHistoryResult(
            CalculationHistory(
              expression: '20 + 7',
              result: '27',
              timestamp: DateTime.utc(2026),
            ),
          );
          expectNoError();
          expect(viewModel.displayText, '27');
        });

        test('ao colar um valor', () async {
          await paste('42');
          expectNoError();
          expect(viewModel.displayText, '42');
        });
      });

      group('N03: valor colado no meio da conta', () {
        test('entra na operação pendente ao escolher outro operador', () async {
          await press('5+');
          await paste('3');
          await press('*2=');
          expect(viewModel.displayText, '16');
        });

        test('é substituído pelo próximo dígito', () async {
          await press('5+');
          await paste('3');
          await press('7=');
          expect(viewModel.displayText, '12');
        });

        test('trocar o operador sem operando não calcula nada', () async {
          await press('5+*');
          expect(viewModel.expressionDisplay, '5 ×');
          await press('2=');
          expect(viewModel.displayText, '10');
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
            expect(viewModel.displayText, expected);
          });
        }

        test('é ignorado em estado de erro', () async {
          await press('5/0=~');
          expect(viewModel.state.errorType, ErrorType.divisionByZero);
        });
      });

      group('N05: porcentagem se comporta como resultado', () {
        test('apagar não altera o valor formatado', () async {
          await press('123456%');
          expect(viewModel.displayText, '1.234,56');
          await press('<');
          expect(viewModel.displayText, '1.234,56');
        });

        test('o próximo dígito substitui o valor', () async {
          await press('50%7');
          expect(viewModel.displayText, '7');
        });

        test('entra na operação pendente ao escolher outro operador', () async {
          await press('200+10%*2=');
          expect(viewModel.displayText, '440');
        });
      });

      group('B01: precisão no encadeamento', () {
        test('1 ÷ 3 × 3 resulta em 1, com ou sem = no meio', () async {
          await press('1/3=*3=');
          expect(viewModel.displayText, '1');
          viewModel.clearDisplay();
          await press('1/3*3=');
          expect(viewModel.displayText, '1');
        });

        test('número em notação científica não perde dígitos', () async {
          await press('123456789*1000*10/10/1000=');
          expect(viewModel.displayText, '123.456.789');
        });

        test('porcentagem usa o valor exato do visor', () async {
          await press('1/3=%*300=');
          expect(viewModel.displayText, '1');
        });

        test('valor colado mantém as casas que o visor não mostra', () async {
          await paste('0,3333333333333333');
          await press('*3=');
          expect(viewModel.displayText, '1');
        });

        test('0,1 + 0,2 − 0,3 resulta em 0', () async {
          await press('0,1+0,2-0,3=');
          expect(viewModel.displayText, '0');
        });

        test('digitar após um resultado descarta o valor exato', () async {
          await press('1/3=5*2=');
          expect(viewModel.displayText, '10');
        });

        test('limpar descarta os valores exatos', () async {
          await press('1/3=');
          viewModel.clearDisplay();
          await press('+2=');
          expect(viewModel.displayText, '2');
        });
      });
    });
  });
}
