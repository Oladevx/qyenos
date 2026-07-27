// QYENOS — Buyer Demand List Screen (Farmer Facing)
// Loop 198, 211, 212: Search, filter, list and map views for open buyer demands.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/presentation/providers/market_demand_providers.dart';
import 'package:qyenos/features/market_demand/presentation/widgets/demand_filter_bar.dart';
import 'package:qyenos/features/market_demand/presentation/widgets/demand_list_card.dart';
import 'package:qyenos/features/market_demand/presentation/widgets/demand_map_view.dart';

class BuyerDemandListScreen extends ConsumerStatefulWidget {
  const BuyerDemandListScreen({super.key});

  @override
  ConsumerState<BuyerDemandListScreen> createState() => _BuyerDemandListScreenState();
}

class _BuyerDemandListScreenState extends ConsumerState<BuyerDemandListScreen> {
  bool _isMapView = false;

  @override
  Widget build(BuildContext context) {
    final activeFarmId = ref.watch(activeFarmIdProvider) ?? 'dev-farm-1';
    final demandsAsync = ref.watch(nearbyDemandsProvider(activeFarmId));
    final filterState = ref.watch(demandFilterStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buyer Market Demands'),
        actions: [
          IconButton(
            icon: Icon(_isMapView ? Icons.list_rounded : Icons.map_rounded),
            tooltip: _isMapView ? 'List View' : 'Map View',
            onPressed: () {
              setState(() {
                _isMapView = !_isMapView;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_border_rounded),
            tooltip: 'My Reservations',
            onPressed: () => context.push('/markets/my-reservations'),
          ),
        ],
      ),
      body: Column(
        children: [
          DemandFilterBar(
            selectedCropId: filterState.cropId,
            selectedRadiusKm: filterState.radiusKm,
            onCropChanged: (cropId) {
              ref.read(demandFilterStateProvider.notifier).state =
                  filterState.copyWith(cropId: cropId);
            },
            onRadiusChanged: (radiusKm) {
              ref.read(demandFilterStateProvider.notifier).state =
                  filterState.copyWith(radiusKm: radiusKm);
            },
          ),
          Expanded(
            child: demandsAsync.when(
              data: (demands) {
                if (demands.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.storefront_outlined, size: 48, color: QyColors.neutral400),
                          SizedBox(height: 12),
                          Text(
                            'No Open Demands Found',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: QyColors.neutral900,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Try widening your crop or distance filter to discover buyer requests.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: QyColors.neutral600),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (_isMapView) {
                  return DemandMapView(
                    demands: demands,
                    onDemandTap: (demand) => _openDemandDetail(context, demand),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: demands.length,
                  itemBuilder: (context, index) {
                    final demand = demands[index];
                    return DemandListCard(
                      demand: demand,
                      onTap: () => _openDemandDetail(context, demand),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => const Center(
                child: Text('Connect to see the latest market demand.'),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: QyColors.primary900,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Post Demand'),
        onPressed: () => context.push('/markets/create-demand'),
      ),
    );
  }

  void _openDemandDetail(BuildContext context, BuyerDemand demand) {
    context.push('/markets/demand/${demand.demandId}', extra: demand);
  }
}
