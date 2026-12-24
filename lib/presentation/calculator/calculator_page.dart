import 'dart:async';

import 'package:calculator_05122025/app/app_scope.dart';
import 'package:calculator_05122025/domain/enums/operations_type.dart';
import 'package:calculator_05122025/domain/gateways/app_logger.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/calculator/calculator_view_model.dart';
import 'package:calculator_05122025/presentation/calculator/widgets/app_drawer_widget.dart';
import 'package:calculator_05122025/presentation/calculator/widgets/calculator_footer_widget.dart';
import 'package:calculator_05122025/presentation/calculator/widgets/calculator_keypad_widget.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_load_status.dart';
import 'package:calculator_05122025/presentation/consent/ad_consent_view_model.dart';
import 'package:calculator_05122025/presentation/consent/widgets/ad_banner_footer_widget.dart';
import 'package:calculator_05122025/presentation/consent/widgets/ad_consent_dialog_widget.dart';
import 'package:calculator_05122025/presentation/imc/imc_calculator_page.dart';
import 'package:calculator_05122025/presentation/scientific/scientific_calculator_page.dart';
import 'package:calculator_05122025/presentation/settings/settings_page.dart';
import 'package:calculator_05122025/presentation/shared/clipboard/clipboard_feedback_mixin.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/history/history_sheet_launcher.dart';
import 'package:calculator_05122025/presentation/shared/keyboard/calculator_key_action.dart';
import 'package:calculator_05122025/presentation/shared/keyboard/calculator_keyboard_handler_mixin.dart';
import 'package:calculator_05122025/presentation/shared/l10n/error_type_l10n_extension.dart';
import 'package:calculator_05122025/presentation/shared/layout/responsive_utils.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:calculator_05122025/presentation/shared/widgets/app_bar_title_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/landscape_layout_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/portrait_layout_widget.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:flutter/services.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class CalculatorPage extends StatefulWidget {
  final CalculatorViewModel? viewModel;

  const CalculatorPage({super.key, this.viewModel});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage>
    with
        ClipboardFeedbackMixin<CalculatorPage>,
        CalculatorKeyboardHandlerMixin<CalculatorPage> {
  late final CalculatorViewModel _viewModel;
  late final bool _ownsViewModel;
  final FocusNode _focusNode = FocusNode();
  StreamSubscription<void>? _inputRejectedSubscription;
  bool _adConsentDialogShown = false;
  late final AdConsentViewModel _adConsent;
  late final AppLogger _logger;

  @override
  void initState() {
    super.initState();
    final dependencies = AppScope.of(context);
    _logger = dependencies.logger;
    _adConsent = dependencies.adConsent;
    _ownsViewModel = widget.viewModel == null;
    _viewModel =
        widget.viewModel ??
        CalculatorViewModel(
          historyRepository: dependencies.calculatorHistory,
          clipboard: dependencies.clipboard,
          logger: _logger,
        );
    _inputRejectedSubscription = _viewModel.inputRejected.listen((_) {
      HapticFeedback.heavyImpact();
    });
    _loadHistory();
    _adConsent.addListener(_handleAdConsentStateChange);
    _adConsent.initialize();
  }

  void _handleAdConsentStateChange() {
    if (_adConsentDialogShown || !mounted) return;
    if (_adConsent.state.loadStatus != AdConsentLoadStatus.pendingUserChoice) {
      return;
    }

    _adConsentDialogShown = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AdConsentDialogWidget(viewModel: _adConsent),
    );
  }

  Future<void> _loadHistory() async {
    try {
      await _viewModel.loadHistory();
    } catch (e, stackTrace) {
      _logger.error(
        'Erro ao carregar o histórico',
        tag: 'CalculatorPage',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  void dispose() {
    _inputRejectedSubscription?.cancel();
    _adConsent.removeListener(_handleAdConsentStateChange);
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    _focusNode.dispose();
    super.dispose();
  }

  void _navigateToImc() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ImcCalculatorPage(),
      ),
    );
  }

  void _navigateToScientific() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ScientificCalculatorPage(),
      ),
    );
  }

  void _navigateToSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SettingsPage(),
      ),
    );
  }

  void _showHistory() {
    HistorySheetLauncher.show(
      context,
      history: _viewModel.history,
      onItemTap: _viewModel.useHistoryResult,
      onClearHistory: _viewModel.clearHistory,
    );
  }

  String _resolveDisplayText(AppLocalizations l10n) =>
      _viewModel.state.errorType?.displayMessage(l10n) ??
      _viewModel.displayText;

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
        _viewModel.clearDisplay();
      case CalculatorKeyAction.digit:
        if (character != null) {
          _viewModel.appendNumber(character);
        }
      case CalculatorKeyAction.decimal:
        _viewModel.appendDecimal();
      case CalculatorKeyAction.add:
        _viewModel.setOperationType(OperationsType.addition);
      case CalculatorKeyAction.subtract:
        _viewModel.setOperationType(OperationsType.subtraction);
      case CalculatorKeyAction.multiply:
        _viewModel.setOperationType(OperationsType.multiplication);
      case CalculatorKeyAction.divide:
        _viewModel.setOperationType(OperationsType.division);
    }
  }

  @override
  void runExtraKey(String? character) {
    if (character == AppStrings.percentSymbol) {
      _viewModel.calculatePercentage();
      return;
    }

    if (character == AppStrings.clearButtonLower ||
        character == AppStrings.clearButtonText) {
      _viewModel.clearDisplay();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: NeumorphicTheme.baseColor(context),
      appBar: NeumorphicAppBar(
        leading: Center(
          child: Neumorphic(
            style: NeumorphicStyle(
              shape: NeumorphicShape.convex,
              boxShape: NeumorphicBoxShape.roundRect(
                BorderRadius.circular(AppSizes.appBarLogoBorderRadius),
              ),
              depth: AppSizes.appBarLogoDepth,
              intensity: AppSizes.appBarLogoIntensity,
              lightSource: LightSource.topLeft,
              color: NeumorphicTheme.baseColor(context),
            ),
            child: Image.asset(
              AppStrings.homeLogoAssetPath,
              width: AppSizes.appBarLogoWidth,
              height: AppSizes.appBarLogoHeight,
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: AppBarTitleWidget(text: l10n.calculatorPageTitle),
        centerTitle: true,
        actions: [
          Builder(
            builder: (context) => NeumorphicButton(
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              style: const NeumorphicStyle(
                depth: AppSizes.appBarMenuButtonDepth,
                intensity: AppSizes.appBarMenuButtonIntensity,
                boxShape: NeumorphicBoxShape.circle(),
              ),
              padding: const EdgeInsets.all(AppSizes.appBarMenuButtonPadding),
              onPressed: () => Scaffold.of(context).openEndDrawer(),
              child: Icon(Icons.menu, color: context.mutedIconColor),
            ),
          ),
        ],
      ),
      endDrawer: AppDrawerWidget(
        onHistoryTap: _showHistory,
        onImcTap: _navigateToImc,
        onScientificTap: _navigateToScientific,
        onSettingsTap: _navigateToSettings,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const CalculatorFooterWidget(),
            Expanded(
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
                                keypad: _CalculatorKeypadSection(
                                  viewModel: _viewModel,
                                ),
                              )
                            : PortraitLayoutWidget(
                                displayText: resolvedDisplayText,
                                expressionDisplay: _viewModel.expressionDisplay,
                                keypad: _CalculatorKeypadSection(
                                  viewModel: _viewModel,
                                ),
                              ),
                      ),
                    );
                  },
                ),
              ),
            ),
            AdBannerFooterWidget(viewModel: _adConsent),
          ],
        ),
      ),
    );
  }
}

class _CalculatorKeypadSection extends StatelessWidget {
  final CalculatorViewModel viewModel;

  const _CalculatorKeypadSection({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return CalculatorKeypadWidget(
      onClear: viewModel.clearDisplay,
      onBackspace: viewModel.backspace,
      onPercentage: viewModel.calculatePercentage,
      onToggleSign: viewModel.toggleSign,
      onDecimal: viewModel.appendDecimal,
      onCalculate: viewModel.calculateResult,
      onNumberPressed: viewModel.appendNumber,
      onOperationPressed: viewModel.setOperationType,
    );
  }
}
