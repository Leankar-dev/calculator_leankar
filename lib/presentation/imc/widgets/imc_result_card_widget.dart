import 'package:calculator_05122025/domain/entities/imc_result.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_classification_badge_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_gauge_widget.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_ideal_weight_widget.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ImcResultCardWidget extends StatelessWidget {
  final ImcResult result;

  const ImcResultCardWidget({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Neumorphic(
      style: NeumorphicStyle(
        depth: AppSizes.imcResultCardDepth,
        intensity: AppSizes.imcResultCardIntensity,
        boxShape: NeumorphicBoxShape.roundRect(
          const BorderRadius.all(
            Radius.circular(AppSizes.imcResultCardBorderRadius),
          ),
        ),
      ),
      padding: const EdgeInsets.all(AppSizes.imcResultCardPadding),
      child: Column(
        children: [
          ImcGaugeWidget(
            imc: result.imc,
            classification: result.classification,
          ),
          const SizedBox(height: AppSizes.imcResultGaugeToBadgeSpacing),
          ImcClassificationBadgeWidget(classification: result.classification),
          const SizedBox(height: AppSizes.imcResultBadgeToDetailSpacing),
          _DetailRow(
            label: l10n.imcWeightLabel,
            value: result.formattedWeight,
          ),
          const SizedBox(height: AppSizes.imcResultDetailRowSpacing),
          _DetailRow(
            label: l10n.imcHeightLabel,
            value: result.formattedHeight,
          ),
          const SizedBox(height: AppSizes.imcIdealWeightSectionSpacing),
          ImcIdealWeightWidget(result: result),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: context.secondaryTextColor),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: AppSizes.imcResultDetailFontSize,
          ),
        ),
      ],
    );
  }
}
