import 'package:calculator_05122025/app/app_scope.dart';
import 'package:calculator_05122025/domain/enums/scientific_function_type.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/scientific/scientific_calculator_view_model.dart';
import 'package:calculator_05122025/presentation/scientific/widgets/scientific_keypad_widget.dart';
import 'package:calculator_05122025/presentation/shared/clipboard/clipboard_feedback_mixin.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/history/history_sheet_launcher.dart';
import 'package:calculator_05122025/presentation/shared/keyboard/calculator_key_action.dart';
import 'package:calculator_05122025/presentation/shared/keyboard/calculator_keyboard_handler_mixin.dart';
import 'package:calculator_05122025/presentation/shared/l10n/scientific_error_type_l10n_extension.dart';
import 'package:calculator_05122025/presentation/shared/layout/responsive_utils.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:calculator_05122025/presentation/shared/widgets/app_back_button_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/app_bar_title_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/landscape_layout_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/portrait_layout_widget.dart';
import 'package:calculator_05122025/utils/constants/app_scientific_lexemes.dart';
import 'package:calculator_05122025/utils/constants/app_scientific_strings.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ScientificCalculatorPage extends StatefulWidget {
  final ScientificCalculatorViewModel? viewModel;

  const ScientificCalculatorPage({super.key, this.viewModel});

  @override
  State<ScientificCalculatorPage> createState() =>
      _ScientificCalculatorPageState();
}

class _ScientificCalculatorPageState extends State<ScientificCalculatorPage>
    with
        ClipboardFeedbackMixin<ScientificCalculatorPage>,
        CalculatorKeyboardHandlerMixin<ScientificCalculatorPage> {
  late final ScientificCalculatorViewModel _viewModel;
  late final bool _ownsViewModel;
  late final AppLogger _logger;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final dependencies = AppScope.of(context);
    _logger = dependencies.logger;
    _ownsViewModel = widget.viewModel == null;
    _viewModel =
        widget.viewModel ??
        ScientificCalculatorViewModel(
          historyRepository: dependencies.scientificHistory,
          clipboard: dependencies.clipboard,
          logger: _logger,
        );
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      await _viewModel.loadHistory();
    } catch (e, stackTrace) {
      _logger.error(
        'Erro ao carregar o histórico',
        tag: 'ScientificCalculatorPage',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  void dispose() {
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  String _resolveDisplayText(AppLocalizations l10n) =>
      _viewModel.state.errorType?.displayMessage(l10n) ??
      _viewModel.resultDisplay;

  @override
  void runKeyAction(CalculatorKeyAction action, String? character) {
    switch (action) {
      case CalculatorKeyAction.copy:
        copyWithFeedback(_viewModel.copyToClipboard);
      case CalculatorKeyAction.paste:
        pasteWithFeedback(_viewModel.pasteFromClipboard);
      case CalculatorKeyAction.calculate:
        _viewModel.calculateResult();
      case CalculatorKeyAction.backspace:
        _viewModel.backspace();
      case CalculatorKeyAction.clear:
        _viewModel.clearAll();
      case CalculatorKeyAction.digit:
        if (character != null) {
          _viewModel.appendNumber(character);
        }
      case CalculatorKeyAction.decimal:
        _viewModel.appendDecimal();
      case CalculatorKeyAction.add:
        _viewModel.setBinaryOperator(AppStrings.additionSymbol);
      case CalculatorKeyAction.subtract:
        _viewModel.setBinaryOperator(AppStrings.subtractionSymbol);
      case CalculatorKeyAction.multiply:
        _viewModel.setBinaryOperator(AppStrings.multiplicationSymbol);
      case CalculatorKeyAction.divide:
        _viewModel.setBinaryOperator(AppStrings.divisionSymbol);
    }
  }

  @override
  void runExtraKey(String? character) {
    if (character == null) return;

    switch (character.toLowerCase()) {
      case 's':
        _viewModel.appendFunction(ScientificFunctionType.sin);
      case 'c':
        _viewModel.appendFunction(ScientificFunctionType.cos);
      case 't':
        _viewModel.appendFunction(ScientificFunctionType.tan);
      case 'l':
        _viewModel.appendFunction(ScientificFunctionType.log);
      case 'n':
        _viewModel.appendFunction(ScientificFunctionType.ln);
      case 'p':
        _viewModel.appendConstant(AppScientificStrings.pi);
      case AppScientificStrings.openParen:
        _viewModel.openParen();
      case AppScientificStrings.closeParen:
        _viewModel.closeParen();
      case AppScientificLexemes.factorial:
        _viewModel.appendFunction(ScientificFunctionType.factorial);
      case AppStrings.percentSymbol:
        _viewModel.calculatePercentage();
      case AppScientificLexemes.power:
        _viewModel.setBinaryOperator(ScientificFunctionType.power.lexeme);
    }
  }

  void _showHistory() {
    HistorySheetLauncher.show(
      context,
      history: _viewModel.history,
      onItemTap: _viewModel.useHistoryResult,
      onClearHistory: _viewModel.clearHistory,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: NeumorphicTheme.baseColor(context),
      appBar: NeumorphicAppBar(
        leading: const AppBackButtonWidget(),
        title: AppBarTitleWidget(text: l10n.scientificPageTitle),
        centerTitle: true,
        actions: [
          NeumorphicButton(
            tooltip: l10n.historyTitle,
            onPressed: _showHistory,
            style: const NeumorphicStyle(
              boxShape: NeumorphicBoxShape.circle(),
              depth: AppSizes.appBarMenuButtonDepth,
              intensity: AppSizes.appBarMenuButtonIntensity,
            ),
            padding: const EdgeInsets.all(AppSizes.appBarMenuButtonPadding),
            child: Icon(Icons.history, color: context.mutedIconColor),
          ),
        ],
      ),
      body: SafeArea(
        child: KeyboardListener(
          focusNode: _focusNode,
          autofocus: true,
          includeSemantics: false,
          onKeyEvent: handleKeyEvent,
          child: ListenableBuilder(
            listenable: _viewModel,
            builder: (context, child) {
              final isLandscape = ResponsiveUtils.isLandscape(context);
              final maxWidth = ResponsiveUtils.getMaxCalculatorWidth();
              final resolvedDisplayText = _resolveDisplayText(l10n);

              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isLandscape ? double.infinity : maxWidth,
                  ),
                  child: isLandscape
                      ? LandscapeLayoutWidget(
                          displayText: resolvedDisplayText,
                          expressionDisplay: _viewModel.expressionDisplay,
                          keypad: _ScientificKeypadSection(
                            viewModel: _viewModel,
                          ),
                        )
                      : PortraitLayoutWidget(
                          fittedRowCount: ScientificKeypadWidget.rowCount,
                          displayText: resolvedDisplayText,
                          expressionDisplay: _viewModel.expressionDisplay,
                          keypad: _ScientificKeypadSection(
                            viewModel: _viewModel,
                          ),
                        ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _ScientificKeypadSection extends StatelessWidget {
  final ScientificCalculatorViewModel viewModel;

  const _ScientificKeypadSection({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return ScientificKeypadWidget(
      angleMode: viewModel.angleMode,
      isShiftActive: viewModel.isShiftActive,
      hasMemoryValue: viewModel.state.hasMemoryValue,
      onToggleAngleMode: viewModel.toggleAngleMode,
      onToggleShift: viewModel.toggleShift,
      onLockShift: viewModel.lockShift,
      onPi: () => viewModel.appendConstant(AppScientificStrings.pi),
      onEuler: () => viewModel.appendConstant(AppScientificStrings.euler),
      onFunction: viewModel.appendFunction,
      onBinaryOperator: viewModel.setBinaryOperator,
      onOpenParen: viewModel.openParen,
      onCloseParen: viewModel.closeParen,
      onMemoryAdd: viewModel.memoryAdd,
      onMemorySubtract: viewModel.memorySubtract,
      onMemoryRecall: viewModel.memoryRecall,
      onMemoryClear: viewModel.memoryClear,
      onClear: viewModel.clearAll,
      onBackspace: viewModel.backspace,
      onPercentage: viewModel.calculatePercentage,
      onDecimal: viewModel.appendDecimal,
      onCalculate: viewModel.calculateResult,
      onNumberPressed: viewModel.appendNumber,
    );
  }
}
