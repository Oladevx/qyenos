// QYENOS — Crop Data Repositories: FirestoreCropRepository
// Loop 146: Concrete repository implementation fetching crops from Firestore.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fpdart/fpdart.dart';
import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/crop/data/models/crop_model.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';
import 'package:qyenos/features/crop/domain/repositories/crop_repository.dart';

class FirestoreCropRepository implements CropRepository {
  FirestoreCropRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<Either<Failure, Crop>> getCropById(String cropId) async {
    try {
      final doc = await _firestore.collection('crops').doc(cropId).get();
      if (!doc.exists || doc.data() == null) {
        return const Left(NotFoundFailure('Crop not found'));
      }
      return Right(CropModel.fromMap(doc.data()!, doc.id));
    } catch (e) {
      return Left(UnexpectedFailure('Failed to fetch crop: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Crop>>> getAllCrops() async {
    try {
      final snapshot = await _firestore.collection('crops').get();
      final crops = snapshot.docs
          .map((doc) => CropModel.fromMap(doc.data(), doc.id))
          .toList();
      return Right(crops);
    } catch (e) {
      return Left(UnexpectedFailure('Failed to fetch crops: $e'));
    }
  }

  @override
  Future<Either<Failure, List<Crop>>> getCropsByCategory(String category) async {
    try {
      final snapshot = await _firestore
          .collection('crops')
          .where('category', isEqualTo: category)
          .get();
      final crops = snapshot.docs
          .map((doc) => CropModel.fromMap(doc.data(), doc.id))
          .toList();
      return Right(crops);
    } catch (e) {
      return Left(UnexpectedFailure('Failed to fetch crops by category: $e'));
    }
  }
}
