// QYENOS — Shared Widgets: FeatureGate
// Loop 017: Gated widget that renders [child] if [flag] is enabled,
// or an optional [fallback] (defaulting to SizedBox.shrink) if disabled.

import 'package:flutter/material.dart';

import 'package:qyenos/core/services/feature_flag_service.dart';

class FeatureGate extends StatelessWidget {
  const FeatureGate({
    super.key,
    required this.flag,
    required this.child,
    required this.isEnabled,
    this.fallback,
  });

  final FeatureFlag flag;
  final Widget child;
  final bool isEnabled;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    if (isEnabled) {
      return child;
    }
    return fallback ?? const SizedBox.shrink();
  }
}
