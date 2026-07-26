// QYENOS — FlavorBanner
// Debug-only ribbon widget overlaid on the app showing the current
// environment flavor. Only rendered in dev and staging builds.
// Invisible in prod — no performance cost.

import 'package:flutter/material.dart';

import 'package:qyenos/core/config/app_config.dart';

/// Wraps any widget tree and renders a colored environment ribbon
/// in the top-right corner when [AppConfig.isDebugBuild] is true.
///
/// Usage (wrap around MaterialApp):
/// ```dart
/// FlavorBanner(child: MaterialApp.router(...))
/// ```
class FlavorBanner extends StatelessWidget {
  const FlavorBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.isInitialized || AppConfig.instance.isProd) {
      return child;
    }

    return Stack(
      children: [
        child,
        Positioned(
          top: 0,
          right: 0,
          child: _BannerRibbon(label: AppConfig.instance.flavorLabel),
        ),
      ],
    );
  }
}

class _BannerRibbon extends StatelessWidget {
  const _BannerRibbon({required this.label});

  final String label;

  Color get _color => switch (label) {
        'DEV' => const Color(0xFF4CAF50),
        'STAGING' => const Color(0xFFFF9800),
        _ => const Color(0xFF9E9E9E),
      };

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: SizedBox(
          width: 80,
          height: 80,
          child: CustomPaint(
            painter: _RibbonPainter(color: _color, label: label),
          ),
        ),
      );
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;

    // Draw the corner triangle
    final path = Path()
      ..moveTo(size.width * 0.4, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.4)
      ..close();
    canvas.drawPath(path, paint);

    // Draw label text
    canvas.save();
    canvas.translate(size.width * 0.78, size.height * 0.12);
    canvas.rotate(0.785); // 45 degrees

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(-textPainter.width / 2, -textPainter.height / 2),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_RibbonPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.label != label;
}
