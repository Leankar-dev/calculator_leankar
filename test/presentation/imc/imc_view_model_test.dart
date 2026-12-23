import 'package:calculator_05122025/domain/enums/imc_classification.dart';
import 'package:calculator_05122025/domain/enums/imc_error_type.dart';
import 'package:calculator_05122025/presentation/imc/imc_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../mocks/mock_app_logger.dart';

void main() {
  late ImcViewModel viewModel;

  setUp(() {
    viewModel = ImcViewModel(logger: MockAppLogger());
  });

  tearDown(() {
    viewModel.dispose();
  });

  group('estado inicial', () {
    test('weightInput deve estar vazio', () {
      expect(viewModel.weightInput, '');
    });

    test('heightInput deve estar vazio', () {
      expect(viewModel.heightInput, '');
    });

    test('result deve ser null', () {
      expect(viewModel.result, isNull);
    });

    test('errorType deve ser null', () {
      expect(viewModel.errorType, isNull);
    });

    test('hasResult deve ser false', () {
      expect(viewModel.hasResult, isFalse);
    });

    test('hasError deve ser false', () {
      expect(viewModel.hasError, isFalse);
    });
  });

  group('setWeight', () {
    test('deve atualizar weightInput', () {
      viewModel.setWeight('70');
      expect(viewModel.weightInput, '70');
    });

    test('deve limpar resultado anterior', () {
      viewModel.setWeight('70');
      viewModel.setHeight('170');
      viewModel.calculate();
      expect(viewModel.hasResult, isTrue);

      viewModel.setWeight('80');
      expect(viewModel.hasResult, isFalse);
    });

    test('deve limpar errorType anterior', () {
      viewModel.setWeight('0');
      viewModel.calculate();
      expect(viewModel.hasError, isTrue);

      viewModel.setWeight('70');
      expect(viewModel.hasError, isFalse);
    });

    test('deve notificar listeners', () {
      int count = 0;
      viewModel.addListener(() => count++);
      viewModel.setWeight('70');
      expect(count, 1);
    });
  });

  group('setHeight', () {
    test('deve atualizar heightInput', () {
      viewModel.setHeight('170');
      expect(viewModel.heightInput, '170');
    });

    test('deve limpar resultado anterior', () {
      viewModel.setWeight('70');
      viewModel.setHeight('170');
      viewModel.calculate();
      expect(viewModel.hasResult, isTrue);

      viewModel.setHeight('180');
      expect(viewModel.hasResult, isFalse);
    });
  });

  group('calculate — casos válidos', () {
    test('70kg 170cm deve produzir IMC normal', () {
      viewModel.setWeight('70');
      viewModel.setHeight('170');
      viewModel.calculate();

      expect(viewModel.hasResult, isTrue);
      expect(viewModel.hasError, isFalse);
      expect(viewModel.result!.classification, ImcClassification.normal);
      expect(viewModel.result!.imc, closeTo(24.22, 0.01));
    });

    test('50kg 170cm deve produzir underweight', () {
      viewModel.setWeight('50');
      viewModel.setHeight('170');
      viewModel.calculate();

      expect(viewModel.result!.classification, ImcClassification.underweight);
    });

    test('90kg 170cm deve produzir obesityI', () {
      viewModel.setWeight('90');
      viewModel.setHeight('170');
      viewModel.calculate();

      expect(viewModel.result!.classification, ImcClassification.obesityI);
    });

    test('deve aceitar vírgula como separador decimal no peso', () {
      viewModel.setWeight('70,5');
      viewModel.setHeight('170');
      viewModel.calculate();

      expect(viewModel.hasResult, isTrue);
      expect(viewModel.result!.weightKg, closeTo(70.5, 0.001));
    });

    test('deve aceitar ponto como separador decimal no peso', () {
      viewModel.setWeight('70.5');
      viewModel.setHeight('170');
      viewModel.calculate();

      expect(viewModel.hasResult, isTrue);
      expect(viewModel.result!.weightKg, closeTo(70.5, 0.001));
    });

    test('deve aceitar vírgula como separador decimal na altura', () {
      viewModel.setWeight('70');
      viewModel.setHeight('170,5');
      viewModel.calculate();

      expect(viewModel.hasResult, isTrue);
    });
  });

  group('calculate — validação de peso', () {
    test('peso vazio deve gerar erro de peso inválido', () {
      viewModel.setHeight('170');
      viewModel.calculate();

      expect(viewModel.hasError, isTrue);
      expect(viewModel.errorType, ImcErrorType.invalidWeight);
    });

    test('peso 0 deve gerar erro', () {
      viewModel.setWeight('0');
      viewModel.setHeight('170');
      viewModel.calculate();

      expect(viewModel.hasError, isTrue);
    });

    test('peso negativo deve gerar erro', () {
      viewModel.setWeight('-5');
      viewModel.setHeight('170');
      viewModel.calculate();

      expect(viewModel.hasError, isTrue);
    });

    test('peso 501 deve gerar erro (acima do limite)', () {
      viewModel.setWeight('501');
      viewModel.setHeight('170');
      viewModel.calculate();

      expect(viewModel.hasError, isTrue);
      expect(viewModel.errorType, ImcErrorType.invalidWeight);
    });

    test('peso 500 deve ser válido (no limite)', () {
      viewModel.setWeight('500');
      viewModel.setHeight('170');
      viewModel.calculate();

      expect(viewModel.hasResult, isTrue);
    });
  });

  group('calculate — validação de altura', () {
    test('altura vazia deve gerar erro de altura inválida', () {
      viewModel.setWeight('70');
      viewModel.calculate();

      expect(viewModel.hasError, isTrue);
      expect(viewModel.errorType, ImcErrorType.invalidHeight);
    });

    test('altura 0 deve gerar erro', () {
      viewModel.setWeight('70');
      viewModel.setHeight('0');
      viewModel.calculate();

      expect(viewModel.hasError, isTrue);
    });

    test('altura 49 deve gerar erro (abaixo do limite)', () {
      viewModel.setWeight('70');
      viewModel.setHeight('49');
      viewModel.calculate();

      expect(viewModel.hasError, isTrue);
      expect(viewModel.errorType, ImcErrorType.invalidHeight);
    });

    test('altura 251 deve gerar erro (acima do limite)', () {
      viewModel.setWeight('70');
      viewModel.setHeight('251');
      viewModel.calculate();

      expect(viewModel.hasError, isTrue);
    });

    test('altura 50 deve ser válida (no limite inferior)', () {
      viewModel.setWeight('70');
      viewModel.setHeight('50');
      viewModel.calculate();

      expect(viewModel.hasResult, isTrue);
    });

    test('altura 250 deve ser válida (no limite superior)', () {
      viewModel.setWeight('70');
      viewModel.setHeight('250');
      viewModel.calculate();

      expect(viewModel.hasResult, isTrue);
    });
  });

  group('calculate — bordas dos limites', () {
    void calculateWith({required String weight, required String height}) {
      viewModel.setWeight(weight);
      viewModel.setHeight(height);
      viewModel.calculate();
    }

    test('peso 0,9 deve gerar erro de peso inválido', () {
      calculateWith(weight: '0,9', height: '170');
      expect(viewModel.errorType, ImcErrorType.invalidWeight);
    });

    test('peso 1 deve ser válido (no limite inferior)', () {
      calculateWith(weight: '1', height: '170');
      expect(viewModel.hasResult, isTrue);
    });

    test('peso 500,1 deve gerar erro de peso inválido', () {
      calculateWith(weight: '500,1', height: '170');
      expect(viewModel.errorType, ImcErrorType.invalidWeight);
    });

    test('altura 49,9 deve gerar erro de altura inválida', () {
      calculateWith(weight: '70', height: '49,9');
      expect(viewModel.errorType, ImcErrorType.invalidHeight);
    });

    test('altura 250,1 deve gerar erro de altura inválida', () {
      calculateWith(weight: '70', height: '250,1');
      expect(viewModel.errorType, ImcErrorType.invalidHeight);
    });
  });

  group('reset', () {
    test('deve limpar todos os campos e resultado', () {
      viewModel.setWeight('70');
      viewModel.setHeight('170');
      viewModel.calculate();
      expect(viewModel.hasResult, isTrue);

      viewModel.reset();

      expect(viewModel.weightInput, '');
      expect(viewModel.heightInput, '');
      expect(viewModel.result, isNull);
      expect(viewModel.errorType, isNull);
      expect(viewModel.hasResult, isFalse);
      expect(viewModel.hasError, isFalse);
    });

    test('deve notificar listeners ao resetar', () {
      int count = 0;
      viewModel.addListener(() => count++);
      viewModel.reset();
      expect(count, 1);
    });
  });

  group('calculate — valores não finitos', () {
    test('peso NaN deve gerar erro de peso inválido', () {
      viewModel.setWeight('NaN');
      viewModel.setHeight('170');

      viewModel.calculate();

      expect(viewModel.errorType, ImcErrorType.invalidWeight);
      expect(viewModel.result, isNull);
    });

    test('peso Infinity deve gerar erro de peso inválido', () {
      viewModel.setWeight('Infinity');
      viewModel.setHeight('170');

      viewModel.calculate();

      expect(viewModel.errorType, ImcErrorType.invalidWeight);
    });

    test('altura NaN deve gerar erro de altura inválida', () {
      viewModel.setWeight('70');
      viewModel.setHeight('NaN');

      viewModel.calculate();

      expect(viewModel.errorType, ImcErrorType.invalidHeight);
      expect(viewModel.result, isNull);
    });
  });
}
