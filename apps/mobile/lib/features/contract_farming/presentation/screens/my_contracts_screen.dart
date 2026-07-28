// QYENOS — Contract Farming Presentation: MyContractsScreen
// Loop 289: Central contract portfolio screen filterable by status (proposed, active, completed, disputed).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/services/analytics_service.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/contract_farming/domain/entities/contract.dart';
import 'package:qyenos/features/contract_farming/presentation/providers/contract_providers.dart';
import 'package:qyenos/features/contract_farming/presentation/screens/contract_management_screen.dart';
import 'package:qyenos/features/contract_farming/presentation/screens/contract_review_screen.dart';

class MyContractsScreen extends ConsumerStatefulWidget {
  const MyContractsScreen({super.key});

  @override
  ConsumerState<MyContractsScreen> createState() => _MyContractsScreenState();
}

class _MyContractsScreenState extends ConsumerState<MyContractsScreen> {
  final AnalyticsService _analytics = AnalyticsService();
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _analytics.logEvent(AnalyticsEvent.contractHistoryViewed);
  }

  @override
  Widget build(BuildContext context) {
    final contractsAsync = ref.watch(userContractsProvider('dev-authenticated-user'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Contracts & Agreements'),
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: QySpacing.md, vertical: QySpacing.sm),
            child: Row(
              children: [
                _filterChip('all', 'All'),
                _filterChip('proposed', 'Proposed'),
                _filterChip('accepted', 'Active'),
                _filterChip('completed', 'Completed'),
                _filterChip('disputed', 'Disputed'),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: contractsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error loading contracts: $err')),
              data: (contracts) {
                final filtered = contracts.where((c) {
                  if (_selectedFilter == 'all') return true;
                  if (_selectedFilter == 'accepted') return c.status == ContractStatus.accepted || c.status == ContractStatus.active;
                  return c.status.name == _selectedFilter;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.description_outlined, size: 48, color: QyColors.neutral400),
                        const SizedBox(height: QySpacing.sm),
                        Text('No contracts found in this status.', style: QyTextStyles.bodyLarge.copyWith(color: QyColors.neutral600)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(QySpacing.md),
                  itemCount: filtered.length,
                  itemBuilder: (ctx, i) {
                    final c = filtered[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: QySpacing.md),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _statusColor(c.status).withOpacity(0.1),
                          child: Icon(Icons.handshake_outlined, color: _statusColor(c.status)),
                        ),
                        title: Text(c.cropName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${c.quantityKg.round()} kg @ ₦${c.pricePerKg.round()}/kg • ₦${c.totalValueNgn.round()}'),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _statusColor(c.status).withOpacity(0.1),
                            borderRadius: QyRadius.smAll,
                          ),
                          child: Text(
                            c.status.name.toUpperCase(),
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: _statusColor(c.status)),
                          ),
                        ),
                        onTap: () {
                          if (c.status == ContractStatus.proposed) {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => ContractReviewScreen(contract: c)),
                            );
                          } else {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => ContractManagementScreen(contract: c)),
                            );
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String key, String label) {
    final isSel = _selectedFilter == key;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: isSel,
        onSelected: (_) => setState(() => _selectedFilter = key),
      ),
    );
  }

  Color _statusColor(ContractStatus status) {
    switch (status) {
      case ContractStatus.proposed:
        return QyColors.accent700;
      case ContractStatus.accepted:
      case ContractStatus.active:
        return QyColors.primary700;
      case ContractStatus.completed:
        return QyColors.success;
      case ContractStatus.disputed:
        return QyColors.error;
      case ContractStatus.cancelled:
        return QyColors.neutral600;
    }
  }
}
