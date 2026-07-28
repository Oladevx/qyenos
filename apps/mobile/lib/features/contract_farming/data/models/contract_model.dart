// QYENOS — Contract Farming Data: ContractModel
// Loop 271: Firestore serialization for Contract.

import 'package:qyenos/features/contract_farming/domain/entities/contract.dart';
import 'package:qyenos/features/contract_farming/domain/entities/contract_milestone.dart';

class ContractModel extends Contract {
  const ContractModel({
    required super.contractId,
    required super.buyerUid,
    required super.farmerUid,
    required super.farmId,
    required super.cropId,
    required super.cropName,
    required super.quantityKg,
    required super.pricePerKg,
    required super.milestones,
    super.qualitySpecifications,
    super.status,
    super.initiatedBy,
    super.supersedes,
    super.pdfUrl,
    required super.createdAt,
    required super.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'buyerUid': buyerUid,
      'farmerUid': farmerUid,
      'farmId': farmId,
      'cropId': cropId,
      'cropName': cropName,
      'quantityKg': quantityKg,
      'pricePerKg': pricePerKg,
      'totalValue': totalValueNgn,
      'milestones': milestones.map((m) => m.toMap()).toList(),
      'qualitySpecifications': qualitySpecifications,
      'status': status.name,
      'initiatedBy': initiatedBy.name,
      'supersedes': supersedes,
      'pdfUrl': pdfUrl,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory ContractModel.fromMap(Map<String, dynamic> map, String id) {
    final milestoneList = (map['milestones'] as List<dynamic>?) ?? [];

    return ContractModel(
      contractId: id,
      buyerUid: map['buyerUid'] as String? ?? '',
      farmerUid: map['farmerUid'] as String? ?? '',
      farmId: map['farmId'] as String? ?? '',
      cropId: map['cropId'] as String? ?? '',
      cropName: map['cropName'] as String? ?? 'Crop',
      quantityKg: (map['quantityKg'] as num?)?.toDouble() ?? 0.0,
      pricePerKg: (map['pricePerKg'] as num?)?.toDouble() ?? 0.0,
      milestones: milestoneList.map((m) => ContractMilestone.fromMap(m as Map<String, dynamic>)).toList(),
      qualitySpecifications: (map['qualitySpecifications'] as Map<String, dynamic>?) ?? {},
      status: ContractStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ContractStatus.proposed,
      ),
      initiatedBy: ContractInitiatedBy.values.firstWhere(
        (e) => e.name == map['initiatedBy'],
        orElse: () => ContractInitiatedBy.buyer,
      ),
      supersedes: map['supersedes'] as String?,
      pdfUrl: map['pdfUrl'] as String?,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(map['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
