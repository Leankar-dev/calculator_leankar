import 'package:calculator_05122025/domain/enums/imc_classification.dart';
import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/imc/imc_classification_color_extension.dart';
import 'package:calculator_05122025/presentation/imc/widgets/imc_status_pill_widget.dart';
import 'package:calculator_05122025/presentation/shared/l10n/imc_classification_l10n_extension.dart';
import 'package:flutter/widgets.dart';

class ImcClassificationBadgeWidget extends StatelessWidget {
  final ImcClassification classification;

  const ImcClassificationBadgeWidget({
    super.key,
    required this.classification,
  });

  @override
  Widget build(BuildContext context) {
    return ImcStatusPillWidget(
      label: classification.localizedLabel(AppLocalizations.of(context)),
      color: classification.color,
    );
  }
}
