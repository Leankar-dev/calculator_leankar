import 'package:calculator_05122025/domain/enums/theme_preference.dart';
import 'package:calculator_05122025/presentation/settings/settings_view_model.dart';
import 'package:calculator_05122025/presentation/settings/widgets/theme_selector_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

import '../../../helpers/l10n_test_app.dart';
import '../../../helpers/roboto_font_loader.dart';
import '../../../mocks/mock_settings_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsViewModel viewModel;

  setUpAll(RobotoFontLoader.load);

  setUp(() async {
    final repository = MockSettingsRepository();
    viewModel = SettingsViewModel(repository: repository);
    await viewModel.loadSettings();
  });

  Widget buildTestWidget() {
    return L10nTestApp(
      child: Scaffold(
        body: ThemeSelectorWidget(viewModel: viewModel),
      ),
    );
  }

  group('ThemeSelectorWidget', () {
    testWidgets('deve renderizar os 3 segmentos de tema', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Sistema'), findsOneWidget);
      expect(find.text('Claro'), findsOneWidget);
      expect(find.text('Escuro'), findsOneWidget);
    });

    testWidgets('deve exibir segmento Claro selecionado em instalação nova', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      final button = tester.widget<SegmentedButton<ThemeMode>>(
        find.byType(SegmentedButton<ThemeMode>),
      );
      expect(button.selected, {ThemeMode.light});
    });

    testWidgets('deve exibir o segmento Escuro quando o tema salvo é escuro', (
      tester,
    ) async {
      final repository = MockSettingsRepository(
        themePreference: ThemePreference.dark,
      );
      viewModel = SettingsViewModel(repository: repository);
      await viewModel.loadSettings();
      await tester.pumpWidget(buildTestWidget());

      final button = tester.widget<SegmentedButton<ThemeMode>>(
        find.byType(SegmentedButton<ThemeMode>),
      );
      expect(button.selected, {ThemeMode.dark});
    });

    testWidgets('deve exibir segmento correto após mudança no viewModel', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      await viewModel.setThemeMode(ThemeMode.dark);
      await tester.pump();

      final button = tester.widget<SegmentedButton<ThemeMode>>(
        find.byType(SegmentedButton<ThemeMode>),
      );
      expect(button.selected, {ThemeMode.dark});
    });

    testWidgets('deve chamar setThemeMode ao selecionar Claro', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      await tester.tap(find.text('Claro'));
      await tester.pump();

      expect(viewModel.themeMode, ThemeMode.light);
    });

    for (final locale in SettingsViewModel.supportedLocales) {
      for (final width in [320.0, 360.0, 411.0, 600.0]) {
        testWidgets('rótulos inteiros e legíveis em $width dp ($locale)', (
          tester,
        ) async {
          const maxSingleLineHeight = 24.0;
          const minReadableScale = 0.9;
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, 800);
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            L10nTestApp(
              locale: locale,
              child: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(AppSizes.settingsBodyPadding),
                  child: ThemeSelectorWidget(
                    viewModel: viewModel,
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          final labels = find.descendant(
            of: find.byType(SegmentedButton<ThemeMode>),
            matching: find.byType(Text),
          );
          expect(labels, findsNWidgets(ThemeMode.values.length));
          for (var index = 0; index < ThemeMode.values.length; index++) {
            final label = labels.at(index);
            final size = tester.getSize(label);
            expect(size.height, lessThan(maxSingleLineHeight));
            expect(
              tester.getRect(label).width / size.width,
              greaterThanOrEqualTo(minReadableScale),
            );
          }
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('deve exibir label APARÊNCIA', (tester) async {
      await tester.pumpWidget(buildTestWidget());

      expect(find.text('APARÊNCIA'), findsOneWidget);
    });
  });
}
