import 'package:calculator_05122025/presentation/shared/layout/orientation_policy.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('OrientationPolicy', () {
    const policy = OrientationPolicy();

    test('trava em retrato abaixo de 600 dp', () {
      expect(policy.preferredFor(599.9), [DeviceOrientation.portraitUp]);
    });

    test('libera todas as orientações a partir de 600 dp', () {
      expect(policy.preferredFor(600), DeviceOrientation.values);
    });
  });
}
