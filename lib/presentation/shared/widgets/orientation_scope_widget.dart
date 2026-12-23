import 'dart:async';

import 'package:calculator_05122025/presentation/shared/layout/orientation_policy.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class OrientationScopeWidget extends StatefulWidget {
  final Widget child;
  final OrientationPolicy policy;

  const OrientationScopeWidget({
    super.key,
    required this.child,
    this.policy = const OrientationPolicy(),
  });

  @override
  State<OrientationScopeWidget> createState() => _OrientationScopeWidgetState();
}

class _OrientationScopeWidgetState extends State<OrientationScopeWidget> {
  List<DeviceOrientation> _requestedOrientations = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final screenSize = MediaQuery.sizeOf(context);
    if (screenSize.isEmpty) return;

    final orientations = widget.policy.preferredFor(screenSize.shortestSide);
    if (listEquals(orientations, _requestedOrientations)) return;

    _requestedOrientations = orientations;
    unawaited(SystemChrome.setPreferredOrientations(orientations));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
