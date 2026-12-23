import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/widgets/history_empty_state_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/history_header_widget.dart';
import 'package:calculator_05122025/presentation/shared/widgets/history_list_widget.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class HistoryBottomSheet extends StatelessWidget {
  final List<CalculationHistory> history;
  final void Function(CalculationHistory) onItemTap;
  final VoidCallback onClearHistory;

  const HistoryBottomSheet({
    super.key,
    required this.history,
    required this.onItemTap,
    required this.onClearHistory,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight:
            MediaQuery.sizeOf(context).height *
            AppSizes.historySheetMaxHeightRatio,
      ),
      decoration: BoxDecoration(
        color: NeumorphicTheme.baseColor(context),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSizes.historySheetBorderRadius),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HistoryHeaderWidget(
            hasHistory: history.isNotEmpty,
            onClearHistory: onClearHistory,
          ),
          const Divider(height: 1),
          Flexible(
            child: history.isEmpty
                ? const HistoryEmptyStateWidget()
                : HistoryListWidget(
                    history: history,
                    onItemTap: onItemTap,
                  ),
          ),
        ],
      ),
    );
  }
}
