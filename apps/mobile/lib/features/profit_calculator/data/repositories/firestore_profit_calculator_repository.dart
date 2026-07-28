// QYENOS — Profit Calculator Data: FirestoreProfitCalculatorRepository
// Loop 231 & 235: Firestore data layer for costInputLibrary & savedProfitScenarios.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/cost_breakdown.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/saved_profit_scenario.dart';

class FirestoreProfitCalculatorRepository {
  FirestoreProfitCalculatorRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Fetches itemized cost breakdown reference data for a crop.
  Future<CostBreakdown?> getCostBreakdown(String cropId) async {
    try {
      final doc = await _firestore.collection('costInputLibrary').doc(cropId).get();
      if (!doc.exists || doc.data() == null) return null;
      return CostBreakdown.fromMap(doc.data()!, cropId);
    } catch (_) {
      return null;
    }
  }

  /// Saves a calculator scenario under savedProfitScenarios/{farmId}/scenarios/{scenarioId}.
  Future<void> saveScenario(SavedProfitScenario scenario) async {
    final docRef = _firestore
        .collection('savedProfitScenarios')
        .doc(scenario.farmId)
        .collection('scenarios')
        .doc(scenario.scenarioId.isEmpty ? null : scenario.scenarioId);

    await docRef.set(scenario.toMap(), SetOptions(merge: true));
  }

  /// Fetches all saved scenarios for a farm.
  Future<List<SavedProfitScenario>> getSavedScenarios(String farmId) async {
    try {
      final snap = await _firestore
          .collection('savedProfitScenarios')
          .doc(farmId)
          .collection('scenarios')
          .orderBy('savedAt', descending: true)
          .get();

      return snap.docs
          .map((doc) => SavedProfitScenario.fromMap(doc.data(), doc.id, farmId))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Deletes a saved scenario.
  Future<void> deleteScenario(String farmId, String scenarioId) async {
    await _firestore
        .collection('savedProfitScenarios')
        .doc(farmId)
        .collection('scenarios')
        .doc(scenarioId)
        .delete();
  }
}
