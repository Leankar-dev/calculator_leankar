import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/widgets/history_clear_dialog_widget.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class HistoryHeaderWidget extends StatelessWidget {
  final bool hasHistory;
  final VoidCallback onClearHistory;

  const HistoryHeaderWidget({
    super.key,
    required this.hasHistory,
    required this.onClearHistory,
  });

  Future<void> _confirmAndClear(BuildContext context) async {
    final isConfirmed = await HistoryClearDialogWidget.confirm(context);
    if (!isConfirmed || !context.mounted) return;
    Navigator.pop(context);
    onClearHistory();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.historyHeaderPaddingH,
        vertical: AppSizes.historyHeaderPaddingV,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l10n.historyTitle,
            style: TextStyle(
              fontSize: AppSizes.historyTitleFontSize,
              fontWeight: FontWeight.bold,
              color: NeumorphicTheme.defaultTextColor(context),
            ),
          ),
          if (hasHistory)
            NeumorphicButton(
              style: NeumorphicStyle(
                depth: AppSizes.historyClearButtonDepth,
                intensity: AppSizes.historyClearButtonIntensity,
                boxShape: NeumorphicBoxShape.roundRect(
                  BorderRadius.circular(
                    AppSizes.historyClearButtonBorderRadius,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.historyClearButtonPaddingH,
                vertical: AppSizes.historyClearButtonPaddingV,
              ),
              onPressed: () => _confirmAndClear(context),
              child: Text(
                l10n.historyClearButton,
                style: const TextStyle(
                  fontSize: AppSizes.historyClearButtonFontSize,
                  color: AppColors.clearHistoryText,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
