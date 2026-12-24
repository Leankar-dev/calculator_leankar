import 'package:calculator_05122025/domain/entities/imc_result.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_classification_badge_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_gauge_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_ideal_weight_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_metric_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_section_card_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

class ImcResultCardWidget extends StatelessWidget {
  final ImcResult result;

  const ImcResultCardWidget({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ImcSectionCardWidget(
      child: Column(
        children: [
          _ResultHeadline(result: result),
          const SizedBox(height: AppSizes.imcResultBlockSpacing),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ImcMetricWidget(
                  label: l10n.imcWeightLabel,
                  value: result.formattedWeight,
                ),
              ),
              Expanded(
                child: ImcMetricWidget(
                  label: l10n.imcHeightLabel,
                  value: result.formattedHeight,
                ),
              ),
            ],
          ),
          const Divider(height: AppSizes.imcResultBlockSpacing * 2),
          ImcIdealWeightWidget(result: result),
        ],
      ),
    );
  }
}

class _ResultHeadline extends StatelessWidget {
  final ImcResult result;

  const _ResultHeadline({required this.result});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: MergeSemantics(
        child: Column(
          children: [
            ImcGaugeWidget(
              imc: result.imc,
              formattedImc: result.formattedImc,
              classification: result.classification,
            ),
            const SizedBox(height: AppSizes.imcResultGaugeToBadgeSpacing),
            ImcClassificationBadgeWidget(classification: result.classification),
          ],
        ),
      ),
    );
  }
}
