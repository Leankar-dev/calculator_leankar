import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:flutter/widgets.dart';

class CenteredContentWidget extends StatelessWidget {
  final Widget child;

  const CenteredContentWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppSizes.maxCalculatorWidth,
        ),
        child: child,
      ),
    );
  }
}
