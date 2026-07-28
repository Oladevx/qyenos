// QYENOS — Contract Farming Domain: ContractTemplate Reference Taxonomy
// Loop 275: Seeded template reference data.

import 'package:qyenos/features/contract_farming/domain/entities/contract_milestone.dart';

class ContractTemplate {
  const ContractTemplate({
    required this.templateId,
    required this.name,
    required this.description,
    required this.cropCategory,
    required this.defaultMilestones,
  });

  final String templateId;
  final String name;
  final String description;
  final String cropCategory;
  final List<ContractMilestone> defaultMilestones;
}

final kSeededContractTemplates = [
  ContractTemplate(
    templateId: 'simple_single_delivery',
    name: 'Simple Single-Delivery',
    description: '100% payment upon harvest delivery & inspection.',
    cropCategory: 'Grains & Cereals',
    defaultMilestones: [
      ContractMilestone(
        id: 'm1',
        description: 'Harvest Delivery & Final Quality Inspection',
        dueDate: DateTime.now().add(const Duration(days: 30)),
        paymentPercentage: 100.0,
      ),
    ],
  ),
  ContractTemplate(
    templateId: 'milestone_multi_delivery',
    name: 'Standard 3-Stage Milestone Agreement',
    description: '30% on planting, 40% mid-season inspection, 30% final delivery.',
    cropCategory: 'All Crops',
    defaultMilestones: [
      ContractMilestone(
        id: 'm1',
        description: 'Planting Confirmation & Sprout Inspection',
        dueDate: DateTime.now().add(const Duration(days: 14)),
        paymentPercentage: 30.0,
      ),
      ContractMilestone(
        id: 'm2',
        description: 'Mid-Season Crop Health & Pest Audit',
        dueDate: DateTime.now().add(const Duration(days: 45)),
        paymentPercentage: 40.0,
      ),
      ContractMilestone(
        id: 'm3',
        description: 'Harvest Delivery & Moisture Verification',
        dueDate: DateTime.now().add(const Duration(days: 90)),
        paymentPercentage: 30.0,
      ),
    ],
  ),
];
