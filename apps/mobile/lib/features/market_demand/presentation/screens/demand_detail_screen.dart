// QYENOS — Demand Detail Screen
// Loop 199 & 201: Detailed view of a buyer demand with pickup map & supply reservation flow.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/presentation/providers/market_demand_providers.dart';
import 'package:qyenos/features/profile/presentation/widgets/verification_badge.dart';

class DemandDetailScreen extends ConsumerStatefulWidget {
  const DemandDetailScreen({
    super.key,
    required this.demandId,
    this.demand,
  });

  final String demandId;
  final BuyerDemand? demand;

  @override
  ConsumerState<DemandDetailScreen> createState() => _DemandDetailScreenState();
}

class _DemandDetailScreenState extends ConsumerState<DemandDetailScreen> {
  final _quantityController = TextEditingController(text: '1000');
  bool _isReserving = false;

  @override
  Widget build(BuildContext context) {
    final currencyFormatter = NumberFormat.currency(symbol: '₦', decimalDigits: 0);
    final demand = widget.demand ??
        BuyerDemand(
          demandId: widget.demandId,
          buyerUid: 'dev-buyer-1',
          cropId: 'maize',
          cropName: 'Maize',
          quantityKg: 5000,
          pricePerKg: 450,
          pickupLocation: const PickupLocation(lat: 9.0765, lng: 7.3986, geohash: 's301234', address: 'Central Market, Abuja'),
          harvestWindowStart: DateTime.now(),
          harvestWindowEnd: DateTime.now().add(const Duration(days: 30)),
          status: DemandStatus.published,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text('${demand.cropName} Demand Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            tooltip: 'Message Buyer',
            onPressed: () {
              context.push('/messaging/thread?demandId=${demand.demandId}&buyerUid=${demand.buyerUid}');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: QyColors.primary900,
                  borderRadius: QyRadius.mdAll,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      demand.cropName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Offered Price: ${currencyFormatter.format(demand.pricePerKg)} per kg',
                      style: const TextStyle(fontSize: 16, color: QyColors.primary200, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _whiteBadge('Total Needed: ${demand.quantityKg.toInt()} kg'),
                        _whiteBadge('Remaining: ${demand.remainingQuantityKg.toInt()} kg'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Buyer Trust & Profile Card
              const Text(
                'Buyer Information',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: QyColors.neutral900),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: QyColors.primary100,
                    child: Icon(Icons.person, color: QyColors.primary700),
                  ),
                  title: Row(
                    children: [
                      Text(demand.buyerName ?? 'Verified Agricultural Buyer', style: const TextStyle(fontWeight: FontWeight.bold)),
                      if (demand.buyerVerificationBadge != null) ...[
                        const SizedBox(width: 6),
                        VerificationBadge(statusString: demand.buyerVerificationBadge!, isCompact: true),
                      ],
                    ],
                  ),
                  subtitle: Text(
                    'Reliability Score: ${demand.buyerReliabilityScore != null ? "${demand.buyerReliabilityScore!.toInt()}%" : "New Buyer (No history yet)"}',
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Quality Requirements
              const Text(
                'Quality Requirements',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: QyColors.neutral900),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _rowDetail('Grade Required:', demand.qualityRequirements.grade),
                      const SizedBox(height: 6),
                      _rowDetail('Certification:', demand.qualityRequirements.certificationRequired ? 'Organic / GAP Required' : 'Standard Quality'),
                      if (demand.qualityRequirements.notes != null && demand.qualityRequirements.notes!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        const Text('Notes:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        Text(demand.qualityRequirements.notes!, style: const TextStyle(fontSize: 13, color: QyColors.neutral600)),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Reserve CTA Container
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: QyColors.accent50,
                  borderRadius: QyRadius.mdAll,
                  border: Border.all(color: QyColors.accent700.withValues(alpha: 0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Commit Your Harvest Supply',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Specify the quantity in kg you want to reserve against this demand.',
                      style: TextStyle(fontSize: 12, color: QyColors.neutral600),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Quantity to Reserve (kg)',
                        prefixIcon: Icon(Icons.scale_rounded),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: QyColors.accent700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        icon: _isReserving
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Icon(Icons.check_circle_rounded),
                        label: Text(_isReserving ? 'Reserving...' : 'Reserve My Supply'),
                        onPressed: _isReserving ? null : _reserveSupply,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _whiteBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _rowDetail(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: QyColors.neutral600)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: QyColors.neutral900)),
      ],
    );
  }

  Future<void> _reserveSupply() async {
    final qty = double.tryParse(_quantityController.text);
    if (qty == null || qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid quantity in kg')),
      );
      return;
    }

    setState(() => _isReserving = true);
    final activeFarmId = ref.read(activeFarmIdProvider) ?? 'dev-farm-1';
    final authState = ref.read(authStateProvider);
    final farmerUid = authState.value?.uid ?? 'dev-farmer-1';

    final reserveUseCase = ref.read(reserveDemandSupplyUseCaseProvider);
    final result = await reserveUseCase.execute(
      demandId: widget.demandId,
      farmId: activeFarmId,
      farmerUid: farmerUid,
      buyerUid: widget.demand?.buyerUid ?? 'dev-buyer-1',
      quantityKg: qty,
    );

    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() => _isReserving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message)),
        );
      },
      (reservation) {
        setState(() => _isReserving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Successfully reserved ${reservation.quantityKg.toInt()}kg of produce!'),
            backgroundColor: QyColors.primary900,
          ),
        );
        context.pop();
      },
    );
  }
}
