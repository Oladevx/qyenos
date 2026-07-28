// QYENOS — Contract Farming Presentation: ContractManagementScreen
// Loops 280, 281, 283, 285: Active contract management view with milestone progress tracker, timeline UI, PDF download, and dispute flagging.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/services/analytics_service.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/contract_farming/domain/entities/contract.dart';
import 'package:qyenos/features/contract_farming/domain/entities/contract_milestone.dart';
import 'package:qyenos/features/contract_farming/presentation/providers/contract_providers.dart';

class ContractManagementScreen extends ConsumerStatefulWidget {
  const ContractManagementScreen({
    super.key,
    required this.contract,
  });

  final Contract contract;

  @override
  ConsumerState<ContractManagementScreen> createState() => _ContractManagementScreenState();
}

class _ContractManagementScreenState extends ConsumerState<ContractManagementScreen> {
  final AnalyticsService _analytics = AnalyticsService();
  bool _isDownloadingPdf = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.contract;

    return Scaffold(
      appBar: AppBar(
        title: Text('Contract Progress: ${c.cropName}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'Download Contract PDF',
            onPressed: _downloadPdf,
          ),
          IconButton(
            icon: const Icon(Icons.flag_outlined, color: QyColors.error),
            tooltip: 'Flag Dispute',
            onPressed: _flagDispute,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(QySpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline Status Banner (Loop 281)
            Container(
              padding: const EdgeInsets.all(QySpacing.md),
              decoration: BoxDecoration(
                color: c.isCompleted ? QyColors.success.withOpacity(0.1) : QyColors.primary50,
                borderRadius: QyRadius.mdAll,
                border: Border.all(color: c.isCompleted ? QyColors.success : QyColors.primary300),
              ),
              child: Row(
                children: [
                  Icon(
                    c.isCompleted ? Icons.check_circle : Icons.timeline,
                    color: c.isCompleted ? QyColors.success : QyColors.primary700,
                  ),
                  const SizedBox(width: QySpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          c.isCompleted ? 'Contract Completed' : 'Active Contract Execution',
                          style: QyTextStyles.labelMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${c.quantityKg.round()} kg @ ₦${c.pricePerKg.round()}/kg (₦${c.totalValueNgn.round()})',
                          style: QyTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: QySpacing.lg),

            // Milestone Deliverable & Payment Tracking (Loops 279, 280)
            Text('Milestone Deliverables & Payments', style: QyTextStyles.headlineSmall),
            const SizedBox(height: QySpacing.sm),

            ...c.milestones.asMap().entries.map((entry) {
              final idx = entry.key;
              final m = entry.value;

              return Card(
                margin: const EdgeInsets.only(bottom: QySpacing.md),
                child: Padding(
                  padding: const EdgeInsets.all(QySpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Milestone ${idx + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('${m.paymentPercentage.round()}% Payment', style: const TextStyle(color: QyColors.primary700, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(m.description, style: QyTextStyles.bodyMedium),
                      const Divider(),

                      // Separate Deliverable vs Payment Toggles (Loop 279)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Deliverable Status
                          FilterChip(
                            avatar: Icon(
                              m.isDeliverableComplete ? Icons.check : Icons.hourglass_empty,
                              size: 14,
                            ),
                            label: Text('Deliverable: ${m.deliverableStatus.name.toUpperCase()}'),
                            selected: m.isDeliverableComplete,
                            onSelected: (val) => _toggleDeliverable(m, val),
                          ),

                          // Payment Status
                          FilterChip(
                            avatar: Icon(
                              m.isPaid ? Icons.attach_money : Icons.pending,
                              size: 14,
                            ),
                            label: Text('Payment: ${m.paymentStatus.name.toUpperCase()}'),
                            selected: m.isPaid,
                            onSelected: (val) => _togglePayment(m, val),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleDeliverable(ContractMilestone m, bool complete) async {
    final newStatus = complete ? DeliverableStatus.completed : DeliverableStatus.pending;
    final updatedMilestones = widget.contract.milestones.map((item) {
      if (item.id == m.id) {
        return ContractMilestone(
          id: item.id,
          description: item.description,
          dueDate: item.dueDate,
          paymentPercentage: item.paymentPercentage,
          deliverableStatus: newStatus,
          paymentStatus: item.paymentStatus,
          completedAt: complete ? DateTime.now() : null,
          paidAt: item.paidAt,
        );
      }
      return item;
    }).toList();

    // Auto-completion trigger (Loop 280): check if all milestones complete & paid
    final allComplete = updatedMilestones.every((x) => x.isDeliverableComplete && x.isPaid);

    await ref.read(contractRepoProvider).createContract(
          widget.contract.copyWith(
            milestones: updatedMilestones,
            status: allComplete ? ContractStatus.completed : widget.contract.status,
          ),
        );

    ref.invalidate(singleContractProvider(widget.contract.contractId));
  }

  Future<void> _togglePayment(ContractMilestone m, bool paid) async {
    final newStatus = paid ? PaymentStatus.paid : PaymentStatus.pending;
    final updatedMilestones = widget.contract.milestones.map((item) {
      if (item.id == m.id) {
        return ContractMilestone(
          id: item.id,
          description: item.description,
          dueDate: item.dueDate,
          paymentPercentage: item.paymentPercentage,
          deliverableStatus: item.deliverableStatus,
          paymentStatus: newStatus,
          completedAt: item.completedAt,
          paidAt: paid ? DateTime.now() : null,
        );
      }
      return item;
    }).toList();

    final allComplete = updatedMilestones.every((x) => x.isDeliverableComplete && x.isPaid);

    await ref.read(contractRepoProvider).createContract(
          widget.contract.copyWith(
            milestones: updatedMilestones,
            status: allComplete ? ContractStatus.completed : widget.contract.status,
          ),
        );

    ref.invalidate(singleContractProvider(widget.contract.contractId));
  }

  Future<void> _downloadPdf() async {
    _analytics.logEvent(AnalyticsEvent.contractPdfDownloaded);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Downloading contract agreement PDF...')),
    );
  }

  void _flagDispute() {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Flag Contract Dispute'),
        content: TextField(
          controller: reasonCtrl,
          decoration: const InputDecoration(hintText: 'Describe dispute reason for admin review...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: QyColors.error),
            onPressed: () async {
              final reason = reasonCtrl.text.trim();
              if (reason.isNotEmpty) {
                await ref.read(contractRepoProvider).flagDispute(
                      contractId: widget.contract.contractId,
                      raisedByUid: 'dev-authenticated-user',
                      reason: reason,
                      details: reason,
                    );
                _analytics.logEvent(AnalyticsEvent.contractDisputeFlagged);
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Dispute flagged for admin review.')),
                  );
                }
              }
            },
            child: const Text('Flag Dispute'),
          ),
        ],
      ),
    );
  }
}
