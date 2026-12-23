import 'package:calculator_05122025/data/repositories/shared_preferences_history_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../mocks/mock_app_logger.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const savedBasicHistory =
      '[{"expression":"1.234,5 + 3","result":"1.237,5","timestamp":"2026-12-22T10:30:00.000Z"},'
      '{"expression":"8 ÷ 2","result":"4","timestamp":"2026-11-08T09:00:00.000Z"}]';
  const savedScientificHistory =
      '[{"expression":"sin(30)","result":"0,5","timestamp":"2026-12-21T08:15:30.123Z"}]';

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'calculation_history': savedBasicHistory,
      'scientific_calculation_history': savedScientificHistory,
    });
  });

  test('lê e regrava o histórico salvo pelas versões publicadas', () async {
    for (final (key, saved, firstExpression) in [
      ('calculation_history', savedBasicHistory, '1.234,5 + 3'),
      ('scientific_calculation_history', savedScientificHistory, 'sin(30)'),
    ]) {
      final repository = SharedPreferencesHistoryRepository(
        key: key,
        logger: MockAppLogger(),
      );
      final loaded = await repository.load();
      expect(loaded.value.first.expression, firstExpression);

      await repository.save(loaded.value);
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString(key), saved);
    }
  });
}
