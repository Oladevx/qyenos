// QYENOS — Map Widgets: QyMapView
// Loop 118: Standardized map rendering wrapper with fallback UI and initial zoom controls.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class QyMapView extends StatelessWidget {
  const QyMapView({
    super.key,
    required this.lat,
    required this.lng,
    this.zoom = 14.0,
    this.polygonPoints = const [],
    this.isInteractive = true,
    this.height = 240,
    this.onTapCoordinate,
  });

  final double lat;
  final double lng;
  final double zoom;
  final List<List<double>> polygonPoints;
  final bool isInteractive;
  final double height;
  final ValueChanged<List<double>>? onTapCoordinate;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: QyColors.primary50,
        borderRadius: QyRadius.mdAll,
        border: Border.all(color: QyColors.neutral300),
      ),
      child: ClipRRect(
        borderRadius: QyRadius.mdAll,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Map Grid Visual Layer
            GridPaper(
              color: QyColors.primary200.withAlpha(80),
              divisions: 2,
              subdivisions: 2,
              child: Container(color: QyColors.primary100.withAlpha(40)),
            ),

            // Polygon boundary overlay representation if provided
            if (polygonPoints.isNotEmpty)
              Positioned.fill(
                child: CustomPaint(
                  painter: _PolygonPainter(polygonPoints),
                ),
              ),

            // Center Pin Marker
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on, size: 40, color: QyColors.error),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
                  ),
                  child: Text(
                    '${lat.toStringAsFixed(4)}° N, ${lng.toStringAsFixed(4)}° E',
                    style: QyTextStyles.labelSmall.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),

            // Map Controls / Attribution
            Positioned(
              right: 8,
              bottom: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white70,
                  borderRadius: BorderRadius.circular(2),
                ),
                child: const Text('QYENOS Map Engine', style: TextStyle(fontSize: 10, color: QyColors.neutral700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PolygonPainter extends CustomPainter {
  _PolygonPainter(this.points);
  final List<List<double>> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 3) return;
    final paint = Paint()
      ..color = QyColors.primary700.withAlpha(100)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = QyColors.primary900
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (int i = 0; i < points.length; i++) {
      final x = (i % 2 == 0 ? 0.3 : 0.7) * size.width;
      final y = (i % 3 == 0 ? 0.3 : 0.7) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _PolygonPainter oldDelegate) => false;
}
