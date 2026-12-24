import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/imc/imc_view_model.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_calculate_button_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_error_message_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_input_field_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_section_card_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/l10n/imc_error_type_l10n_extension.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:material_ui/material_ui.dart';

class ImcFormWidget extends StatelessWidget {
  final ImcViewModel viewModel;
  final TextEditingController weightController;
  final TextEditingController heightController;
  final VoidCallback onCalculate;

  const ImcFormWidget({
    super.key,
    required this.viewModel,
    required this.weightController,
    required this.heightController,
    required this.onCalculate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final errorMessage = viewModel.errorType?.localizedMessage(l10n);
    return ImcSectionCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ResponsiveFieldPair(
            first: ImcInputFieldWidget(
              label: l10n.imcWeightLabel,
              unit: AppStrings.imcWeightUnit,
              hint: AppStrings.imcWeightHint,
              icon: Icons.monitor_weight_outlined,
              controller: weightController,
              onChanged: viewModel.setWeight,
              textInputAction: TextInputAction.next,
              hasError: viewModel.hasWeightError,
            ),
            second: ImcInputFieldWidget(
              label: l10n.imcHeightLabel,
              unit: AppStrings.imcHeightUnit,
              hint: AppStrings.imcHeightHint,
              icon: Icons.height,
              controller: heightController,
              onChanged: viewModel.setHeight,
              textInputAction: TextInputAction.done,
              onSubmitted: onCalculate,
              hasError: viewModel.hasHeightError,
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: AppSizes.imcErrorTopSpacing),
            ImcErrorMessageWidget(message: errorMessage),
          ],
          const SizedBox(height: AppSizes.imcInputToButtonSpacing),
          ImcCalculateButtonWidget(onPressed: onCalculate),
        ],
      ),
    );
  }
}

class _ResponsiveFieldPair extends StatelessWidget {
  final Widget first;
  final Widget second;

  const _ResponsiveFieldPair({required this.first, required this.second});

  @override
  Widget build(BuildContext context) {
    final sideBySideMinWidth = MediaQuery.textScalerOf(
      context,
    ).scale(AppSizes.imcSideBySideFieldsMinWidth);
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;
        final fieldWidth = availableWidth >= sideBySideMinWidth
            ? (availableWidth - AppSizes.imcFieldSpacing) / 2
            : availableWidth;
        return Wrap(
          spacing: AppSizes.imcFieldSpacing,
          runSpacing: AppSizes.imcFieldSpacing,
          children: [
            SizedBox(width: fieldWidth, child: first),
            SizedBox(width: fieldWidth, child: second),
          ],
        );
      },
    );
  }
}
