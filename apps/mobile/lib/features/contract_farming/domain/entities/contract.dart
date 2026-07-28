// QYENOS — Contract Farming Domain: Contract Entity
// Loops 271, 276, 277: Formal contract agreement record.

import 'package:qyenos/features/contract_farming/domain/entities/contract_milestone.dart';

enum ContractStatus { proposed, accepted, active, completed, disputed, cancelled }
enum ContractInitiatedBy { buyer, farmer }

class Contract {
  const Contract({
    required this.contractId,
    required this.buyerUid,
    required this.farmerUid,
    required this.farmId,
    required this.cropId,
    required this.cropName,
    required this.quantityKg,
    required this.pricePerKg,
    required this.milestones,
    this.qualitySpecifications = const {},
    this.status = ContractStatus.proposed,
    this.initiatedBy = ContractInitiatedBy.buyer,
    this.supersedes,
    this.pdfUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  final String contractId;
  final String buyerUid;
  final String farmerUid;
  final String farmId;
  final String cropId;
  final String cropName;
  final double quantityKg;
  final double pricePerKg;
  final List<ContractMilestone> milestones;
  final Map<String, dynamic> qualitySpecifications;
  final ContractStatus status;
  final ContractInitiatedBy initiatedBy;
  final String? supersedes;
  final String? pdfUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  double get totalValueNgn => quantityKg * pricePerKg;
  bool get isActive => status == ContractStatus.active || status == ContractStatus.accepted;
  bool get isCompleted => status == ContractStatus.completed;

  Contract copyWith({
    String? contractId,
    String? buyerUid,
    String? farmerUid,
    String? farmId,
    String? cropId,
    String? cropName,
    double? quantityKg,
    double? pricePerKg,
    List<ContractMilestone>? milestones,
    Map<String, dynamic>? qualitySpecifications,
    ContractStatus? status,
    ContractInitiatedBy? initiatedBy,
    String? supersedes,
    String? pdfUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Contract(
      contractId: contractId ?? this.contractId,
      buyerUid: buyerUid ?? this.buyerUid,
      farmerUid: farmerUid ?? this.farmerUid,
      farmId: farmId ?? this.farmId,
      cropId: cropId ?? this.cropId,
      cropName: cropName ?? this.cropName,
      quantityKg: quantityKg ?? this.quantityKg,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      milestones: milestones ?? this.milestones,
      qualitySpecifications: qualitySpecifications ?? this.qualitySpecifications,
      status: status ?? this.status,
      initiatedBy: initiatedBy ?? this.initiatedBy,
      supersedes: supersedes ?? this.supersedes,
      pdfUrl: pdfUrl ?? this.pdfUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
