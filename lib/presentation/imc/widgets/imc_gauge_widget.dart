import 'dart:math' as math;

import 'package:calculator_05122025/domain/enums/imc_classification.dart';
import 'package:calculator_05122025/presentation/imc/imc_classification_color_extension.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_colors.dart';
import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:calculator_05122025/presentation/shared/theme/theme_colors_extension.dart';
import 'package:calculator_05122025/utils/constants/app_strings.dart';
import 'package:gusto_neumorphic/gusto_neumorphic.dart';

class ImcGaugeWidget extends StatelessWidget {
  final double imc;
  final String formattedImc;
  final ImcClassification classification;

  const ImcGaugeWidget({
    super.key,
    required this.imc,
    required this.formattedImc,
    required this.classification,
  });

  @override
  Widget build(BuildContext context) {
    final markerFillColor = NeumorphicTheme.baseColor(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.imcGaugeMaxWidth),
      child: AspectRatio(
        aspectRatio:
            AppSizes.imcGaugeMaxWidth /
            (AppSizes.imcGaugeMaxWidth / 2 + AppSizes.imcGaugeMarkerRadius),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: AppSizes.imcGaugeMinImc, end: imc),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppSizes.imcGaugeAnimationDuration,
          curve: Curves.easeOutCubic,
          builder: (context, markerImc, child) => CustomPaint(
            painter: _GaugePainter(
              markerImc: markerImc,
              classification: classification,
              markerFillColor: markerFillColor,
            ),
            child: child,
          ),
          child: _GaugeValue(formattedImc: formattedImc),
        ),
      ),
    );
  }
}

class _GaugeValue extends StatelessWidget {
  final String formattedImc;

  const _GaugeValue({required this.formattedImc});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: FractionallySizedBox(
        widthFactor: AppSizes.imcGaugeValueWidthFactor,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                formattedImc,
                style: TextStyle(
                  fontSize: AppSizes.imcGaugeValueFontSize,
                  height: AppSizes.imcGaugeValueLineHeight,
                  fontWeight: FontWeight.w700,
                  color: context.primaryTextColor,
                ),
              ),
              Text(
                AppStrings.imcUnit,
                style: TextStyle(
                  fontSize: AppSizes.imcGaugeUnitFontSize,
                  color: context.supportingTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double markerImc;
  final ImcClassification classification;
  final Color markerFillColor;

  const _GaugePainter({
    required this.markerImc,
    required this.classification,
    required this.markerFillColor,
  });

  double _angleFor(double imc) {
    final clampedImc = imc.clamp(
      AppSizes.imcGaugeMinImc,
      AppSizes.imcGaugeMaxImc,
    );
    final progress =
        (clampedImc - AppSizes.imcGaugeMinImc) /
        (AppSizes.imcGaugeMaxImc - AppSizes.imcGaugeMinImc);
    return math.pi * (1 + progress);
  }

  @override
  void paint(Canvas canvas, Size size) {
    const markerRadius = AppSizes.imcGaugeMarkerRadius;
    final center = Offset(size.width / 2, size.height - markerRadius);
    final radius = size.width / 2 - markerRadius;
    _paintSegments(canvas, Rect.fromCircle(center: center, radius: radius));
    _paintMarker(
      canvas,
      center + Offset.fromDirection(_angleFor(markerImc), radius),
    );
  }

  void _paintSegments(Canvas canvas, Rect arcBounds) {
    for (final segment in ImcClassification.values) {
      final startAngle =
          _angleFor(segment.minImc) + AppSizes.imcGaugeSegmentGap / 2;
      final endAngle =
          _angleFor(segment.maxImc) - AppSizes.imcGaugeSegmentGap / 2;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = AppSizes.imcGaugeStrokeWidth
        ..color = segment == classification
            ? segment.color
            : segment.color.withValues(alpha: AppColors.imcGaugeInactiveAlpha);
      canvas.drawArc(
        arcBounds,
        startAngle,
        endAngle - startAngle,
        false,
        paint,
      );
    }
  }

  void _paintMarker(Canvas canvas, Offset position) {
    canvas
      ..drawCircle(
        position,
        AppSizes.imcGaugeMarkerRadius,
        Paint()..color = markerFillColor,
      )
      ..drawCircle(
        position,
        AppSizes.imcGaugeMarkerRadius - AppSizes.imcGaugeMarkerBorderWidth / 2,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = AppSizes.imcGaugeMarkerBorderWidth
          ..color = classification.color,
      );
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) =>
      oldDelegate.markerImc != markerImc ||
      oldDelegate.classification != classification ||
      oldDelegate.markerFillColor != markerFillColor;
}
