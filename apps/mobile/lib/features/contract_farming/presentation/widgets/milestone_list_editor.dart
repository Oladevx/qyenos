// QYENOS — Contract Farming Presentation: MilestoneListEditor
// Loop 278: Multi-milestone definition editor with real-time 100% payment percentage sum validation.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/contract_farming/domain/entities/contract_milestone.dart';

class MilestoneListEditor extends StatefulWidget {
  const MilestoneListEditor({
    super.key,
    required this.milestones,
    required this.onMilestonesChanged,
  });

  final List<ContractMilestone> milestones;
  final ValueChanged<List<ContractMilestone>> onMilestonesChanged;

  @override
  State<MilestoneListEditor> createState() => _MilestoneListEditorState();
}

class _MilestoneListEditorState extends State<MilestoneListEditor> {
  double get totalPercentage =>
      widget.milestones.fold(0.0, (sum, m) => sum + m.paymentPercentage);

  bool get isValidSum => (totalPercentage - 100.0).abs() < 0.01;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Contract Milestones', style: QyTextStyles.labelLarge),
            Text(
              'Sum: ${totalPercentage.round()}% / 100%',
              style: QyTextStyles.labelMedium.copyWith(
                color: isValidSum ? QyColors.success : QyColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        // Real-time Sum Validation Feedback (Loop 278)
        if (!isValidSum)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(
              'Milestone payment percentages must sum to exactly 100%.',
              style: QyTextStyles.bodySmall.copyWith(color: QyColors.error),
            ),
          ),

        const SizedBox(height: QySpacing.xs),

        ...widget.milestones.asMap().entries.map((entry) {
          final idx = entry.key;
          final m = entry.value;
          return Card(
            margin: const EdgeInsets.only(bottom: QySpacing.sm),
            child: Padding(
              padding: const EdgeInsets.all(QySpacing.md),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: QyColors.primary100,
                    child: Text('${idx + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.description, style: QyTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                        Text('Due: ${m.dueDate.year}-${m.dueDate.month.toString().padLeft(2, '0')}-${m.dueDate.day.toString().padLeft(2, '0')} • ${m.paymentPercentage.round()}% Payment', style: QyTextStyles.bodySmall),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: QyColors.error),
                    onPressed: () => _removeMilestone(idx),
                  ),
                ],
              ),
            ),
          );
        }),

        const SizedBox(height: QySpacing.xs),
        OutlinedButton.icon(
          icon: const Icon(Icons.add),
          label: const Text('Add Milestone'),
          onPressed: _showAddMilestoneDialog,
        ),
      ],
    );
  }

  void _removeMilestone(int index) {
    final updated = List<ContractMilestone>.from(widget.milestones)..removeAt(index);
    widget.onMilestonesChanged(updated);
  }

  void _showAddMilestoneDialog() {
    final descCtrl = TextEditingController();
    final percentCtrl = TextEditingController(text: '30');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Contract Milestone'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: 'Milestone Deliverable Description'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: percentCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Payment Percentage (%)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final desc = descCtrl.text.trim();
              final percent = double.tryParse(percentCtrl.text.trim()) ?? 0.0;
              if (desc.isNotEmpty && percent > 0) {
                final newM = ContractMilestone(
                  id: 'm_${DateTime.now().millisecondsSinceEpoch}',
                  description: desc,
                  dueDate: DateTime.now().add(const Duration(days: 30)),
                  paymentPercentage: percent,
                );
                widget.onMilestonesChanged([...widget.milestones, newM]);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
