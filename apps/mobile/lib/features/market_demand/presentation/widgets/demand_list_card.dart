// QYENOS — DemandListCard Widget
// Loop 198: Card widget displaying summary of open buyer demand.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/profile/presentation/widgets/verification_badge.dart';

class DemandListCard extends StatelessWidget {
  const DemandListCard({
    super.key,
    required this.demand,
    required this.onTap,
  });

  final BuyerDemand demand;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(symbol: '₦', decimalDigits: 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: QyRadius.mdAll),
      child: InkWell(
        onTap: onTap,
        borderRadius: QyRadius.mdAll,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: QyColors.primary900.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.eco_rounded,
                          color: QyColors.primary900,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            demand.cropName,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: QyColors.neutral900,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                demand.buyerName ?? 'Verified Buyer',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: QyColors.neutral600,
                                ),
                              ),
                              if (demand.buyerVerificationBadge != null) ...[
                                const SizedBox(width: 4),
                                VerificationBadge(
                                  statusString: demand.buyerVerificationBadge!,
                                  isCompact: true,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: QyColors.primary900,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${currencyFormatter.format(demand.pricePerKg)}/kg',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _infoChip(
                    Icons.scale_rounded,
                    '${demand.remainingQuantityKg.toStringAsFixed(0)} kg needed',
                  ),
                  _infoChip(
                    Icons.date_range_rounded,
                    'By ${DateFormat('MMM d').format(demand.harvestWindowEnd)}',
                  ),
                ],
              ),
              if (demand.qualityRequirements.grade != 'Any') ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: QyColors.accent700.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Grade: ${demand.qualityRequirements.grade}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: QyColors.accent700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: QyColors.neutral600),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: QyColors.neutral600),
        ),
      ],
    );
  }
}
