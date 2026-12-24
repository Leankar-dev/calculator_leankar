import 'package:calculator_05122025/domain/entities/imc_result.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/imc/imc_classification_color_extension.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_detail_row_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_section_title_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_status_pill_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:material_ui/material_ui.dart';

class ImcIdealWeightWidget extends StatelessWidget {
  final ImcResult result;

  const ImcIdealWeightWidget({super.key, required this.result});

  bool get _isWithinRange => result.idealWeightDifference == 0.0;

  String _statusLabel(AppLocalizations l10n) {
    if (_isWithinRange) return l10n.imcIdealWeightOnRange;
    if (result.idealWeightDifference < 0) return l10n.imcIdealWeightBelow;
    return l10n.imcIdealWeightAbove;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ImcSectionTitleWidget(text: l10n.imcIdealWeightTitle),
        const SizedBox(height: AppSizes.imcSectionTitleSpacing),
        ImcDetailRowWidget(
          label: l10n.imcIdealWeightRangeLabel,
          trailing: _DetailValue(text: result.formattedIdealWeightRange),
        ),
        if (!_isWithinRange) ...[
          const SizedBox(height: AppSizes.imcDetailRowSpacing),
          ImcDetailRowWidget(
            label: l10n.imcIdealWeightDiffLabel,
            trailing: _DetailValue(text: result.formattedIdealWeightDifference),
          ),
        ],
        const SizedBox(height: AppSizes.imcDetailRowSpacing),
        ImcDetailRowWidget(
          label: l10n.imcIdealWeightStatusLabel,
          trailing: ImcStatusPillWidget(
            label: _statusLabel(l10n),
            color: result.classification.color,
          ),
        ),
      ],
    );
  }
}

class _DetailValue extends StatelessWidget {
  final String text;

  const _DetailValue({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: AppSizes.imcDetailFontSize,
        fontWeight: FontWeight.w600,
        color: context.primaryTextColor,
      ),
    );
  }
}
