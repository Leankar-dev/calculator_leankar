import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:flutter/widgets.dart';

class ImcStatusDotWidget extends StatelessWidget {
  final Color color;

  const ImcStatusDotWidget({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: AppSizes.imcStatusDotSize,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
