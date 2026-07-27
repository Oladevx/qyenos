// QYENOS — DemandRecommendationHomeWidget
// Loop 223: Ambient buyer demand recommendation card for farmer home dashboard.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/market_demand/presentation/providers/market_demand_providers.dart';

class DemandRecommendationHomeWidget extends ConsumerWidget {
  const DemandRecommendationHomeWidget({super.key, required this.farmId});

  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final demandsAsync = ref.watch(nearbyDemandsProvider(farmId));

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: QyRadius.mdAll),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: QyRadius.mdAll,
          gradient: const LinearGradient(
            colors: [Color(0xFFECFDF5), Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: demandsAsync.when(
          data: (demands) {
            if (demands.isEmpty) {
              return Row(
                children: [
                  const Icon(Icons.storefront_outlined, color: QyColors.primary900),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'No open buyer demands nearby right now.',
                      style: TextStyle(fontSize: 13, color: QyColors.neutral600),
                    ),
                  ),
                ],
              );
            }

            final top = demands.first;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: QyColors.primary900, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Matched Buyer Opportunity',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: QyColors.primary900,
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => context.go('/markets/demands'),
                      child: const Text('See All'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Buyer needs ${top.quantityKg.toStringAsFixed(0)}kg of ${top.cropName} @ ₦${top.pricePerKg.toStringAsFixed(0)}/kg',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: QyColors.neutral900,
                  ),
                ),
              ],
            );
          },
          loading: () => const SizedBox(
            height: 40,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
          error: (err, _) => const Text(
            'Connect to see latest buyer demands',
            style: TextStyle(fontSize: 12, color: QyColors.neutral600),
          ),
        ),
      ),
    );
  }
}
