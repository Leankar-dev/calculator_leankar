import 'package:calculator_05122025/controllers/imc_controller.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/utils/constants/app_colors.dart';
import 'package:calculator_05122025/utils/constants/app_sizes.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:calculator_05122025/utils/enums/imc_error_type.dart';
import 'package:calculator_05122025/utils/extensions/theme_colors_extension.dart';
import 'package:calculator_05122025/widgets/app_back_button_widget.dart';
import 'package:calculator_05122025/widgets/app_bar_title_widget.dart';
import 'package:calculator_05122025/widgets/centered_content_widget.dart';
import 'package:calculator_05122025/widgets/imc/imc_calculate_button_widget.dart';
import 'package:calculator_05122025/widgets/imc/imc_disclaimer_widget.dart';
import 'package:calculator_05122025/widgets/imc/imc_input_field_widget.dart';
import 'package:calculator_05122025/widgets/imc/imc_result_card_widget.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ImcCalculatorPage extends StatefulWidget {
  const ImcCalculatorPage({super.key});

  @override
  State<ImcCalculatorPage> createState() => _ImcCalculatorPageState();
}

class _ImcCalculatorPageState extends State<ImcCalculatorPage> {
  final ImcController _controller = ImcController();
  final TextEditingController _weightTextController = TextEditingController();
  final TextEditingController _heightTextController = TextEditingController();
  final GlobalKey _resultKey = GlobalKey();

  @override
  void dispose() {
    _controller.dispose();
    _weightTextController.dispose();
    _heightTextController.dispose();
    super.dispose();
  }

  void _onReset() {
    _controller.reset();
    _weightTextController.clear();
    _heightTextController.clear();
  }

  void _onCalculate() {
    FocusManager.instance.primaryFocus?.unfocus();
    _controller.calculate();
    if (!_controller.hasResult) return;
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
    switch (_controller.errorType) {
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
        actions: [
          NeumorphicButton(
            style: const NeumorphicStyle(
              depth: AppSizes.imcResetButtonDepth,
              intensity: AppSizes.imcResetButtonIntensity,
              boxShape: NeumorphicBoxShape.circle(),
            ),
            padding: const EdgeInsets.all(AppSizes.imcResetButtonPadding),
            onPressed: _onReset,
            child: Icon(Icons.refresh, color: context.mutedIconColor),
          ),
          const SizedBox(width: AppSizes.imcResetButtonTrailingSpacing),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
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
                      onChanged: _controller.setWeight,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppSizes.imcInputSpacing),
                    ImcInputFieldWidget(
                      label: l10n.imcHeightLabel,
                      unit: AppStrings.imcHeightUnit,
                      hint: AppStrings.imcHeightHint,
                      controller: _heightTextController,
                      onChanged: _controller.setHeight,
                      textInputAction: TextInputAction.done,
                      onSubmitted: _onCalculate,
                    ),
                    const SizedBox(height: AppSizes.imcErrorBottomSpacing),
                    if (_controller.hasError)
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
                    if (_controller.hasResult) ...[
                      const SizedBox(height: AppSizes.imcButtonToResultSpacing),
                      ImcResultCardWidget(
                        key: _resultKey,
                        result: _controller.result!,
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
