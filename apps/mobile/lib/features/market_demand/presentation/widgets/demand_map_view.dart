// QYENOS — DemandMapView Widget
// Loop 212: Map view displaying buyer demands as pins.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';

class DemandMapView extends StatelessWidget {
  const DemandMapView({
    super.key,
    required this.demands,
    required this.onDemandTap,
  });

  final List<BuyerDemand> demands;
  final ValueChanged<BuyerDemand> onDemandTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE5E7EB),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.map_rounded,
              size: 48,
              color: QyColors.primary900,
            ),
            const SizedBox(height: 12),
            Text(
              '${demands.length} Demand Pins Nearby',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: QyColors.neutral900,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: demands.take(4).map((demand) {
                return ActionChip(
                  avatar: const Icon(Icons.location_on, size: 16, color: QyColors.primary900),
                  label: Text('${demand.cropName} (${demand.quantityKg.toInt()}kg)'),
                  onPressed: () => onDemandTap(demand),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
