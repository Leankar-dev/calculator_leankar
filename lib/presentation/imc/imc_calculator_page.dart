import 'package:calculator_05122025/app/app_scope.dart';
import 'package:calculator_05122025/domain/enums/imc_error_type.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/imc/imc_view_model.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_calculate_button_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_disclaimer_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_input_field_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_result_card_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:calculator_05122025/presentation/shared/widgets/app_back_button_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/app_bar_title_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/centered_content_widget.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ImcCalculatorPage extends StatefulWidget {
  const ImcCalculatorPage({super.key});

  @override
  State<ImcCalculatorPage> createState() => _ImcCalculatorPageState();
}

class _ImcCalculatorPageState extends State<ImcCalculatorPage> {
  late final ImcViewModel _viewModel;
  final TextEditingController _weightTextController = TextEditingController();
  final TextEditingController _heightTextController = TextEditingController();
  final GlobalKey _resultKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _viewModel = ImcViewModel(logger: AppScope.of(context).logger);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _weightTextController.dispose();
    _heightTextController.dispose();
    super.dispose();
  }

  void _onReset() {
    _viewModel.reset();
    _weightTextController.clear();
    _heightTextController.clear();
  }

  void _onCalculate() {
    FocusManager.instance.primaryFocus?.unfocus();
    _viewModel.calculate();
    if (!_viewModel.hasResult) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToResult());
  }

  void _scrollToResult() {
    final resultContext = _resultKey.currentContext;
    if (resultContext == null) return;
    Scrollable.ensureVisible(
      resultContext,
      duration: MediaQuery.disableAnimationsOf(resultContext)
          ? Duration.zero
          : AppSizes.imcResultScrollDuration,
      curve: Curves.easeOut,
    );
  }

  String _resolveErrorMessage(AppLocalizations l10n) {
    switch (_viewModel.errorType) {
      case ImcErrorType.invalidWeight:
        return l10n.imcInvalidWeightError;
      case ImcErrorType.invalidHeight:
        return l10n.imcInvalidHeightError;
      case ImcErrorType.calculationError:
        return l10n.imcCalculationError;
      case null:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: NeumorphicTheme.baseColor(context),
      appBar: NeumorphicAppBar(
        leading: const AppBackButtonWidget(),
        title: AppBarTitleWidget(text: l10n.imcPageTitle),
        centerTitle: true,
        actions: [
          NeumorphicButton(
            tooltip: l10n.imcResetTooltip,
            style: const NeumorphicStyle(
              depth: AppSizes.imcResetButtonDepth,
              intensity: AppSizes.imcResetButtonIntensity,
              boxShape: NeumorphicBoxShape.circle(),
            ),
            padding: const EdgeInsets.all(AppSizes.imcResetButtonPadding),
            onPressed: _onReset,
            child: Icon(Icons.refresh, color: context.mutedIconColor),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.imcBodyPadding),
              child: CenteredContentWidget(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ImcInputFieldWidget(
                      label: l10n.imcWeightLabel,
                      unit: AppStrings.imcWeightUnit,
                      hint: AppStrings.imcWeightHint,
                      controller: _weightTextController,
                      onChanged: _viewModel.setWeight,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSizes.imcInputSpacing),
                    ImcInputFieldWidget(
                      label: l10n.imcHeightLabel,
                      unit: AppStrings.imcHeightUnit,
                      hint: AppStrings.imcHeightHint,
                      controller: _heightTextController,
                      onChanged: _viewModel.setHeight,
                      textInputAction: TextInputAction.done,
                      onSubmitted: _onCalculate,
                    ),
                    const SizedBox(height: AppSizes.imcInputToButtonSpacing),
                    if (_viewModel.hasError)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppSizes.imcErrorBottomSpacing,
                        ),
                        child: Text(
                          _resolveErrorMessage(l10n),
                          style: const TextStyle(
                            color: AppColors.clearButton,
                            fontSize: AppSizes.imcErrorFontSize,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    Center(
                      child: ImcCalculateButtonWidget(
                        onPressed: _onCalculate,
                      ),
                    ),
                    if (_viewModel.hasResult) ...[
                      const SizedBox(height: AppSizes.imcButtonToResultSpacing),
                      ImcResultCardWidget(
                        key: _resultKey,
                        result: _viewModel.result!,
                      ),
                      const SizedBox(
                        height: AppSizes.imcResultToDisclaimerSpacing,
                      ),
                      const ImcDisclaimerWidget(),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
