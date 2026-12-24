import 'package:calculator_05122025/presentation/shared/layout/compact_keypad_scope.dart';
import 'package:calculator_05122025/presentation/shared/layout/responsive_utils.dart';
import 'package:flutter/widgets.dart';

class FittedKeypadWidget extends StatelessWidget {
  final int rowCount;
  final Widget keypad;

  const FittedKeypadWidget({
    super.key,
    required this.rowCount,
    required this.keypad,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final rowHeight = ResponsiveUtils.getFittedKeypadRowHeight(
          context,
          availableHeight: constraints.maxHeight,
          rowCount: rowCount,
        );
        return SingleChildScrollView(
          child: rowHeight == null
              ? keypad
              : CompactKeypadScope(rowHeight: rowHeight, child: keypad),
        );
      },
    );
  }
}
