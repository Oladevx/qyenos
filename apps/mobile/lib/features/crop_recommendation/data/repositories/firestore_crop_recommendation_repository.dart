// QYENOS — Crop Recommendation Data Repositories: FirestoreCropRecommendationRepository
// Loop 154: Concrete implementation fetching and persisting crop recommendations from Firestore.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';
import 'package:qyenos/features/crop_recommendation/domain/repositories/crop_recommendation_repository.dart';

class FirestoreCropRecommendationRepository
    implements CropRecommendationRepository {
  FirestoreCropRecommendationRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<Either<Failure, CropRecommendationGeneration>> getLatestRecommendation(
    String farmId,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('cropRecommendations')
          .doc(farmId)
          .collection('generations')
          .orderBy('generatedAt', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        return const Left(NotFoundFailure('No recommendation history found'));
      }

      final doc = snapshot.docs.first;
      return Right(
        CropRecommendationGeneration.fromMap(doc.data(), farmId, doc.id),
      );
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to fetch latest crop recommendation: $e'),
      );
    }
  }

  @override
  Future<Either<Failure, List<CropRecommendationGeneration>>>
      getRecommendationHistory(String farmId) async {
    try {
      final snapshot = await _firestore
          .collection('cropRecommendations')
          .doc(farmId)
          .collection('generations')
          .orderBy('generatedAt', descending: true)
          .get();

      final history = snapshot.docs
          .map(
            (doc) => CropRecommendationGeneration.fromMap(
              doc.data(),
              farmId,
              doc.id,
            ),
          )
          .toList();

      return Right(history);
    } catch (e) {
      return Left(
        UnexpectedFailure('Failed to fetch recommendation history: $e'),
      );
    }
  }

  @override
  Future<Either<Failure, CropRecommendationGeneration>> invokeRecommendation(
    String farmId,
  ) async {
    try {
      // In client production environment, calls Cloud Function invokeAgent.
      // Stubbed here to generate a deterministic mock recommendation.
      final genId = _firestore.collection('cropRecommendations').doc().id;
      final mockResults = [
        const CropRecommendationResult(
          cropId: 'maize',
          cropName: 'Maize',
          imageUrl: 'https://images.unsplash.com/photo-1551754655-cd27e38d2076',
          expectedRevenue: 450000.0,
          expectedCost: 85000.0,
          roi: 429.4,
          riskScore: 3.0,
          rationale:
              'Top recommendation due to high soil pH fit (6.5) and low risk score.',
          keyFactors: [
            'Expected ROI: 429.4%',
            'Risk Score: 3.0/10 (Low)',
            'High soil pH compatibility',
          ],
        ),
        const CropRecommendationResult(
          cropId: 'rice',
          cropName: 'Rice',
          imageUrl: 'https://images.unsplash.com/photo-1586201375761-83865001e31c',
          expectedRevenue: 1064000.0,
          expectedCost: 120000.0,
          roi: 786.6,
          riskScore: 5.0,
          rationale: 'High expected revenue, moderate water requirement risk.',
          keyFactors: [
            'Expected ROI: 786.6%',
            'Risk Score: 5.0/10 (Medium)',
            'Paddy ecosystem compatibility',
          ],
        ),
        const CropRecommendationResult(
          cropId: 'cassava',
          cropName: 'Cassava',
          imageUrl: 'https://images.unsplash.com/photo-1592394533824-9440e5d68530',
          expectedRevenue: 1275000.0,
          expectedCost: 60000.0,
          roi: 2025.0,
          riskScore: 2.0,
          rationale: 'Extremely resilient drought-tolerant crop with high ROI.',
          keyFactors: [
            'Expected ROI: 2025.0%',
            'Risk Score: 2.0/10 (Low)',
            'Drought-tolerant root tuber',
          ],
        ),
      ];

      final generation = CropRecommendationGeneration(
        farmId: farmId,
        generationId: genId,
        results: mockResults,
        generatedAt: DateTime.now(),
        fallbackUsed: false,
        season: '2026 Wet Season',
      );

      // Persist generation doc
      await _firestore
          .collection('cropRecommendations')
          .doc(farmId)
          .collection('generations')
          .doc(genId)
          .set(generation.toMap());

      return Right(generation);
    } catch (e) {
      return Left(
        ServerFailure('Failed to invoke recommendation agent: $e'),
      );
    }
  }
}
