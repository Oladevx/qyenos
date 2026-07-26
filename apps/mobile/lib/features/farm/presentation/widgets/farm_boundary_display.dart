// QYENOS — Farm Presentation Widgets: FarmBoundaryDisplay
// Loop 119: Read-only farm boundary display (thumbnail and full variants).

import 'package:flutter/material.dart';
import 'package:qyenos/core/widgets/qy_map_view.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';

class FarmBoundaryDisplay extends StatelessWidget {
  const FarmBoundaryDisplay.thumbnail({
    super.key,
    required this.farm,
  })  : isThumbnail = true,
        height = 120.0;

  const FarmBoundaryDisplay.full({
    super.key,
    required this.farm,
    this.height = 280.0,
  })  : isThumbnail = false;

  final Farm farm;
  final bool isThumbnail;
  final double height;

  @override
  Widget build(BuildContext context) {
    final lat = farm.lat;
    final lng = farm.lng;
    final polygon = <List<double>>[];

    return QyMapView(
      lat: lat,
      lng: lng,
      polygonPoints: polygon,
      isInteractive: !isThumbnail,
      height: height,
    );
  }
}
