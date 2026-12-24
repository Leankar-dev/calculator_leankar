import 'package:flutter/widgets.dart';

class CompactKeypadScope extends InheritedWidget {
  final double rowHeight;

  const CompactKeypadScope({
    super.key,
    required this.rowHeight,
    required super.child,
  });

  static double? maybeRowHeightOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<CompactKeypadScope>()
      ?.rowHeight;

  @override
  bool updateShouldNotify(CompactKeypadScope oldWidget) =>
      rowHeight != oldWidget.rowHeight;
}
