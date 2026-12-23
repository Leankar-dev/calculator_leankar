import 'package:calculator_05122025/l10n/app_localizations.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class HistoryEmptyStateWidget extends StatelessWidget {
  const HistoryEmptyStateWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.historyEmptyPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.history,
              size: AppSizes.historyEmptyIconSize,
              color: context.disabledContentColor,
            ),
            const SizedBox(height: AppSizes.historyEmptyIconSpacing),
            Text(
              l10n.historyEmptyMessage,
              style: TextStyle(
                fontSize: AppSizes.historyEmptyFontSize,
                color: context.secondaryTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
