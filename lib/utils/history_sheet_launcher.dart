import 'package:calculator_05122025/models/calculation_history.dart';
import 'package:calculator_05122025/widgets/history_bottom_sheet.dart';
import 'package:material_ui/material_ui.dart';

abstract final class HistorySheetLauncher {
  static Future<void> show(
    BuildContext context, {
    required List<CalculationHistory> history,
    required void Function(CalculationHistory) onItemTap,
    required VoidCallback onClearHistory,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => HistoryBottomSheet(
        history: history,
        onItemTap: onItemTap,
        onClearHistory: onClearHistory,
      ),
    );
  }
}
