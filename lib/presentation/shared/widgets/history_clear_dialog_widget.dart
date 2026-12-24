import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class HistoryClearDialogWidget extends StatelessWidget {
  const HistoryClearDialogWidget({super.key});

  static Future<bool> confirm(BuildContext context) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const HistoryClearDialogWidget(),
    );
    return isConfirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Dialog(
      backgroundColor: NeumorphicTheme.baseColor(context),
      constraints: const BoxConstraints(
        minWidth: AppSizes.minWidth,
        maxWidth: AppSizes.maxCalculatorWidth,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(AppSizes.historyClearDialogBorderRadius),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.historyClearDialogPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.historyClearConfirmTitle,
              style: TextStyle(
                fontSize: AppSizes.historyTitleFontSize,
                fontWeight: FontWeight.bold,
                color: context.primaryTextColor,
              ),
            ),
            const SizedBox(
              height: AppSizes.historyClearDialogTitleBodySpacing,
            ),
            Text(
              l10n.historyClearConfirmBody,
              style: TextStyle(
                fontSize: AppSizes.historyClearDialogBodyFontSize,
                color: context.primaryTextColor,
              ),
            ),
            const SizedBox(
              height: AppSizes.historyClearDialogBodyButtonsSpacing,
            ),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: AppSizes.historyClearDialogButtonSpacing,
              runSpacing: AppSizes.historyClearDialogButtonSpacing,
              children: [
                _HistoryClearDialogButton(
                  label: MaterialLocalizations.of(context).cancelButtonLabel,
                  color: context.primaryTextColor,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
                _HistoryClearDialogButton(
                  label: l10n.historyClearButton,
                  color: AppColors.clearHistoryText,
                  onPressed: () => Navigator.of(context).pop(true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryClearDialogButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _HistoryClearDialogButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return NeumorphicButton(
      style: NeumorphicStyle(
        depth: AppSizes.historyClearButtonDepth,
        intensity: AppSizes.historyClearButtonIntensity,
        boxShape: NeumorphicBoxShape.roundRect(
          BorderRadius.circular(AppSizes.historyClearButtonBorderRadius),
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.historyClearDialogPadding,
        vertical: AppSizes.historyHeaderPaddingV,
      ),
      onPressed: onPressed,
      child: Text(
        label,
        style: TextStyle(
          fontSize: AppSizes.historyClearButtonFontSize,
          color: color,
        ),
      ),
    );
  }
}
