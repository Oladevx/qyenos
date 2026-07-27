// QYENOS — Firestore Buyer Demand Repository
// Loop 196 & 198: Concrete implementation of BuyerDemandRepository.
// Handles draft-then-publish status filtering and status-gated public discovery.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/market_demand/data/models/buyer_demand_model.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/domain/repositories/buyer_demand_repository.dart';

class FirestoreBuyerDemandRepository implements BuyerDemandRepository {
  FirestoreBuyerDemandRepository({
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFirestore _firestore;
  final FirebaseFunctions _functions;

  CollectionReference<Map<String, dynamic>> get _demandsRef =>
      _firestore.collection('buyerDemands');

  @override
  Future<Either<Failure, BuyerDemand>> createDemand(BuyerDemand demand) async {
    try {
      final docRef = _demandsRef.doc();
      final model = BuyerDemandModel.fromEntity(
        demand.copyWith(demandId: docRef.id, status: DemandStatus.draft),
      );
      await docRef.set(model.toMap());
      return Right(model);
    } catch (e) {
      return Left(ServerFailure('Failed to create draft demand: $e'));
    }
  }

  @override
  Future<Either<Failure, BuyerDemand>> getDemand(String demandId) async {
    try {
      final doc = await _demandsRef.doc(demandId).get();
      if (!doc.exists || doc.data() == null) {
        return const Left(NotFoundFailure('Demand not found'));
      }
      return Right(BuyerDemandModel.fromMap(doc.data()!, doc.id));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to fetch demand: $e'));
    }
  }

  @override
  Future<Either<Failure, List<BuyerDemand>>> getDemandsNearFarm({
    required double lat,
    required double lng,
    double radiusKm = 50.0,
    String? cropId,
    double? minPrice,
    String? sortOption,
  }) async {
    try {
      // Delegates to getDemandsNearFarm Cloud Function (Loop 200) for multi-box geohash query.
      // Fallback: direct Firestore query filtering published demands.
      try {
        final callable = _functions.httpsCallable('getDemandsNearFarm');
        final response = await callable.call<Map<String, dynamic>>({
          'lat': lat,
          'lng': lng,
          'radiusKm': radiusKm,
          if (cropId != null) 'cropId': cropId,
          if (minPrice != null) 'minPrice': minPrice,
          if (sortOption != null) 'sortOption': sortOption,
        });

        final rawList = (response.data['demands'] as List<dynamic>?) ?? [];
        final demands = rawList
            .map((e) => BuyerDemandModel.fromMap(e as Map<String, dynamic>, e['demandId'] as String? ?? ''))
            .toList();

        return Right(demands);
      } catch (_) {
        // Client-side fallback query on published demands
        Query<Map<String, dynamic>> query =
            _demandsRef.where('status', isEqualTo: 'published');

        if (cropId != null && cropId.isNotEmpty) {
          query = query.where('cropId', isEqualTo: cropId);
        }

        final snapshot = await query.limit(50).get();
        final demands = snapshot.docs
            .map((doc) => BuyerDemandModel.fromMap(doc.data(), doc.id))
            .where((d) => !d.isExpired)
            .toList();

        return Right(demands);
      }
    } catch (e) {
      return Left(UnexpectedFailure('Failed to query nearby demands: $e'));
    }
  }

  @override
  Future<Either<Failure, BuyerDemand>> publishDemand(String demandId) async {
    try {
      final now = DateTime.now();
      await _demandsRef.doc(demandId).update({
        'status': 'published',
        'updatedAt': now.toIso8601String(),
      });

      final updated = await getDemand(demandId);
      return updated;
    } catch (e) {
      return Left(ServerFailure('Failed to publish demand: $e'));
    }
  }

  @override
  Future<Either<Failure, BuyerDemand>> updateDemand(BuyerDemand demand) async {
    try {
      final model = BuyerDemandModel.fromEntity(
        demand.copyWith(updatedAt: DateTime.now()),
      );
      await _demandsRef.doc(demand.demandId).update(model.toMap());
      return Right(model);
    } catch (e) {
      return Left(ServerFailure('Failed to update demand: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> closeDemand(String demandId) async {
    try {
      await _demandsRef.doc(demandId).update({
        'status': 'closed',
        'updatedAt': DateTime.now().toIso8601String(),
      });
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure('Failed to close demand: $e'));
    }
  }
}
