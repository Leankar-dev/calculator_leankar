import 'package:calculator_05122025/domain/services/number_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NumberParser', () {
    group('parse', () {
      test('deve fazer parse de número simples', () {
        expect(NumberParser.parse('42'), 42);
        expect(NumberParser.parse('0'), 0);
        expect(NumberParser.parse('-5'), -5);
      });

      test('deve fazer parse de número com vírgula decimal', () {
        expect(NumberParser.parse('3,14'), 3.14);
        expect(NumberParser.parse('0,5'), 0.5);
      });

      test('deve fazer parse de número com separador de milhares', () {
        expect(NumberParser.parse('1.000'), 1000);
        expect(NumberParser.parse('1.000.000'), 1000000);
        expect(NumberParser.parse('999.999.999'), 999999999);
      });

      test('deve fazer parse de decimal com milhares', () {
        expect(NumberParser.parse('1.234,56'), 1234.56);
      });

      test('deve fazer parse de notação científica', () {
        expect(NumberParser.parse('1e5'), 100000);
        expect(NumberParser.parse('1,5e3'), 1500);
      });

      test('deve retornar null para string inválida', () {
        expect(NumberParser.parse('abc'), isNull);
        expect(NumberParser.parse(''), isNull);
      });

      test('deve fazer parse de número negativo', () {
        expect(NumberParser.parse('-1.000'), -1000);
        expect(NumberParser.parse('-3,14'), -3.14);
      });

      test(
        'deve interpretar ponto como decimal quando inequívoco (formato internacional)',
        () {
          expect(NumberParser.parse('3.14'), 3.14);
          expect(NumberParser.parse('19.99'), 19.99);
          expect(NumberParser.parse('0.5'), 0.5);
          expect(NumberParser.parse('-3.14'), -3.14);
        },
      );

      test(
        'deve continuar interpretando ponto como milhar quando ambíguo (3 dígitos após)',
        () {
          expect(NumberParser.parse('1.234'), 1234);
          expect(NumberParser.parse('12.345,67'), 12345.67);
        },
      );
      test(
        'deve interpretar ponto como decimal quando a parte inteira começa com zero ou tem mais de 3 dígitos',
        () {
          expect(NumberParser.parse('0.123'), 0.123);
          expect(NumberParser.parse('-0.123'), -0.123);
          expect(NumberParser.parse('1234.567'), 1234.567);
          expect(NumberParser.parse('.123'), 0.123);
        },
      );

      test('deve aceitar vírgula decimal sem dígitos após ela', () {
        expect(NumberParser.parse('5,'), 5);
      });

      test('deve retornar null para valores não finitos', () {
        expect(NumberParser.parse('NaN'), isNull);
        expect(NumberParser.parse('Infinity'), isNull);
        expect(NumberParser.parse('1e999'), isNull);
      });
    });

    group('isAmbiguousDotSeparated', () {
      test('ponto único com três dígitos após é ambíguo', () {
        for (final text in [
          '3.141',
          '1.250',
          '-1.250',
          '+12.345',
          ' 999.000 ',
        ]) {
          expect(
            NumberParser.isAmbiguousDotSeparated(text),
            isTrue,
            reason: text,
          );
        }
      });

      test('formatos com uma única leitura não são ambíguos', () {
        for (final text in [
          '1.250,5',
          '1250,5',
          '0.123',
          '-0.123',
          '1234.567',
          '1.234.567',
          '3.14',
          '3.1415',
          '1.2e5',
          '1250',
          'abc.def',
          '',
        ]) {
          expect(
            NumberParser.isAmbiguousDotSeparated(text),
            isFalse,
            reason: text,
          );
        }
      });
    });
  });
}
