import 'package:calculator_05122025/app/app_scope.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/imc/imc_view_model.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_classification_table_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_disclaimer_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_form_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_result_card_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:calculator_05122025/presentation/shared/widgets/app_back_button_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/app_bar_title_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/centered_content_widget.dart';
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
            final result = _viewModel.result;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.imcBodyPadding),
              child: CenteredContentWidget(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ImcFormWidget(
                      viewModel: _viewModel,
                      weightController: _weightTextController,
                      heightController: _heightTextController,
                      onCalculate: _onCalculate,
                    ),
                    const SizedBox(height: AppSizes.imcSectionSpacing),
                    if (result != null) ...[
                      ImcResultCardWidget(key: _resultKey, result: result),
                      const SizedBox(height: AppSizes.imcSectionSpacing),
                    ],
                    ImcClassificationTableWidget(
                      current: result?.classification,
                    ),
                    if (result != null) ...[
                      const SizedBox(height: AppSizes.imcSectionSpacing),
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
