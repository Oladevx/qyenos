// QYENOS — Contract Farming Data: FirestoreContractRepository
// Loops 271, 275, 283, 289: Data access repository for contracts and disputes.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qyenos/features/contract_farming/data/models/contract_model.dart';
import 'package:qyenos/features/contract_farming/domain/entities/contract.dart';

class FirestoreContractRepository {
  FirestoreContractRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Creates a contract proposal.
  Future<void> createContract(Contract contract) async {
    final model = ContractModel(
      contractId: contract.contractId,
      buyerUid: contract.buyerUid,
      farmerUid: contract.farmerUid,
      farmId: contract.farmId,
      cropId: contract.cropId,
      cropName: contract.cropName,
      quantityKg: contract.quantityKg,
      pricePerKg: contract.pricePerKg,
      milestones: contract.milestones,
      qualitySpecifications: contract.qualitySpecifications,
      status: contract.status,
      initiatedBy: contract.initiatedBy,
      supersedes: contract.supersedes,
      pdfUrl: contract.pdfUrl,
      createdAt: contract.createdAt,
      updatedAt: contract.updatedAt,
    );

    await _firestore.collection('contracts').doc(contract.contractId).set(model.toMap());
  }

  /// Fetches a specific contract.
  Future<Contract?> getContract(String contractId) async {
    try {
      final doc = await _firestore.collection('contracts').doc(contractId).get();
      if (!doc.exists) return null;
      return ContractModel.fromMap(doc.data()!, doc.id);
    } catch (_) {
      return null;
    }
  }

  /// Fetches all contracts where user is buyer or farmer.
  Future<List<Contract>> getContractsForUser(String uid) async {
    try {
      final buyerSnap = await _firestore.collection('contracts').where('buyerUid', isEqualTo: uid).get();
      final farmerSnap = await _firestore.collection('contracts').where('farmerUid', isEqualTo: uid).get();

      final docs = [...buyerSnap.docs, ...farmerSnap.docs];
      final map = <String, Contract>{};
      for (final d in docs) {
        map[d.id] = ContractModel.fromMap(d.data(), d.id);
      }
      return map.values.toList();
    } catch (_) {
      return [];
    }
  }

  /// Flags a contract dispute.
  Future<void> flagDispute({
    required String contractId,
    required String raisedByUid,
    required String reason,
    required String details,
  }) async {
    final disputeId = 'disp_${DateTime.now().millisecondsSinceEpoch}';
    await _firestore.collection('contractDisputes').doc(disputeId).set({
      'disputeId': disputeId,
      'contractId': contractId,
      'raisedByUid': raisedByUid,
      'reason': reason,
      'details': details,
      'status': 'open',
      'createdAt': DateTime.now().toIso8601String(),
    });

    await _firestore.collection('contracts').doc(contractId).update({
      'status': ContractStatus.disputed.name,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }
}
