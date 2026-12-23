import 'package:calculator_05122025/domain/entities/calculation_history.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/widgets/history_item_widget.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class HistoryListWidget extends StatelessWidget {
  final List<CalculationHistory> history;
  final void Function(CalculationHistory) onItemTap;

  const HistoryListWidget({
    super.key,
    required this.history,
    required this.onItemTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(
        vertical: AppSizes.historyListPaddingV,
      ),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final item = history[index];
        return HistoryItemWidget(
          item: item,
          onItemTap: onItemTap,
        );
      },
    );
  }
}
