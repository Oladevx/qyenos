// QYENOS — My Reservations Screen
// Loop 201, 202, 218: Screen showing farmer's active reservations with "Mark as Fulfilled" action.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/market_demand/presentation/providers/market_demand_providers.dart';

class MyReservationsScreen extends ConsumerWidget {
  const MyReservationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final farmerUid = authState.value?.uid ?? 'dev-farmer-1';
    final reservationsAsync = ref.watch(farmerReservationsProvider(farmerUid));
    final currencyFormatter = NumberFormat.currency(symbol: '₦', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Committed Reservations'),
      ),
      body: reservationsAsync.when(
        data: (reservations) {
          if (reservations.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bookmark_border_rounded, size: 48, color: QyColors.neutral400),
                    SizedBox(height: 12),
                    Text(
                      'No Active Reservations Yet',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: QyColors.neutral900),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Browse open buyer demands and reserve your harvest supply.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: QyColors.neutral600),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final res = reservations[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            res.cropName ?? 'Reserved Produce',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: res.isFulfilled
                                  ? QyColors.primary900
                                  : (res.isCancelled ? Colors.red : QyColors.accent700),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              res.status.name.toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Quantity: ${res.quantityKg.toInt()} kg'),
                      if (res.pricePerKg != null)
                        Text('Price: ${currencyFormatter.format(res.pricePerKg)}/kg (Est: ${currencyFormatter.format(res.estimatedTotalPayout)})'),
                      const SizedBox(height: 12),
                      if (res.isActive)
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(foregroundColor: QyColors.primary900),
                          icon: const Icon(Icons.check_circle_outline_rounded, size: 16),
                          label: const Text('Mark as Fulfilled'),
                          onPressed: () async {
                            final repo = ref.read(demandReservationRepositoryProvider);
                            await repo.markReservationFulfilled(res.reservationId);
                            ref.invalidate(farmerReservationsProvider(farmerUid));
                          },
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => const Center(child: Text('Failed to load reservations')),
      ),
    );
  }
}
