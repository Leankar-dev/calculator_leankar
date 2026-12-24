import 'package:calculator_05122025/domain/enums/imc_classification.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/imc/imc_classification_color_extension.dart';
import 'package:calculator_05122025/presentation/imc/imc_classification_range_extension.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_section_card_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_section_title_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_status_dot_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/l10n/imc_classification_l10n_extension.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:material_ui/material_ui.dart';

class ImcClassificationTableWidget extends StatelessWidget {
  final ImcClassification? current;

  const ImcClassificationTableWidget({super.key, this.current});

  @override
  Widget build(BuildContext context) {
    return ImcSectionCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ImcSectionTitleWidget(
            text: AppLocalizations.of(context).imcClassificationTableTitle,
          ),
          const SizedBox(height: AppSizes.imcSectionTitleSpacing),
          for (final classification in ImcClassification.values)
            _ClassificationRow(
              classification: classification,
              isCurrent: classification == current,
            ),
        ],
      ),
    );
  }
}

class _ClassificationRow extends StatelessWidget {
  final ImcClassification classification;
  final bool isCurrent;

  const _ClassificationRow({
    required this.classification,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: AppSizes.imcTableRowFontSize,
      fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400,
      color: isCurrent ? context.primaryTextColor : context.supportingTextColor,
    );
    return MergeSemantics(
      child: Semantics(
        selected: isCurrent,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.imcTableRowPaddingH,
            vertical: AppSizes.imcTableRowPaddingV,
          ),
          decoration: BoxDecoration(
            color: isCurrent
                ? classification.color.withValues(
                    alpha: AppColors.imcHighlightAlpha,
                  )
                : null,
            borderRadius: BorderRadius.circular(
              AppSizes.imcTableRowBorderRadius,
            ),
          ),
          child: Row(
            children: [
              ImcStatusDotWidget(color: classification.color),
              const SizedBox(width: AppSizes.imcTableRowDotSpacing),
              Expanded(
                child: Text(
                  classification.localizedLabel(AppLocalizations.of(context)),
                  style: textStyle,
                ),
              ),
              Text(classification.formattedRange, style: textStyle),
            ],
          ),
        ),
      ),
    );
  }
}
