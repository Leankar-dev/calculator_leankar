import 'package:calculator_05122025/presentation/shared/constants/app_sizes.dart';
import 'package:flutter/services.dart';

final class OrientationPolicy {
  const OrientationPolicy();

  List<DeviceOrientation> preferredFor(double shortestSide) {
    if (shortestSide >= AppSizes.tabletBreakpoint) {
      return DeviceOrientation.values;
    }
    return const [DeviceOrientation.portraitUp];
  }
}
