import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ImcSectionCardWidget extends StatelessWidget {
  final Widget child;

  const ImcSectionCardWidget({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Neumorphic(
      style: NeumorphicStyle(
        depth: AppSizes.imcCardDepth,
        intensity: AppSizes.imcCardIntensity,
        boxShape: NeumorphicBoxShape.roundRect(
          BorderRadius.circular(AppSizes.imcCardBorderRadius),
        ),
      ),
      padding: const EdgeInsets.all(AppSizes.imcCardPadding),
      child: child,
    );
  }
}
