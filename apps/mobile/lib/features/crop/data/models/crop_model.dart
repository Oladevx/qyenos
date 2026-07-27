// QYENOS — Crop Data Models: CropModel
// Loop 146: Data model for Firestore crops collection.

import 'package:qyenos/features/crop/domain/entities/crop.dart';

class CropModel extends Crop {
  const CropModel({
    required super.id,
    required super.name,
    required super.category,
    required super.imageUrl,
    required super.description,
    required super.commonNames,
    required super.typicalYieldPerHectare,
    required super.typicalInputCostPerHectare,
    required super.waterRequirement,
    required super.soilPhMin,
    required super.soilPhMax,
  });

  factory CropModel.fromMap(Map<String, dynamic> map, String id) {
    final crop = Crop.fromMap(map, id);
    return CropModel(
      id: crop.id,
      name: crop.name,
      category: crop.category,
      imageUrl: crop.imageUrl,
      description: crop.description,
      commonNames: crop.commonNames,
      typicalYieldPerHectare: crop.typicalYieldPerHectare,
      typicalInputCostPerHectare: crop.typicalInputCostPerHectare,
      waterRequirement: crop.waterRequirement,
      soilPhMin: crop.soilPhMin,
      soilPhMax: crop.soilPhMax,
    );
  }

  factory CropModel.fromEntity(Crop crop) {
    return CropModel(
      id: crop.id,
      name: crop.name,
      category: crop.category,
      imageUrl: crop.imageUrl,
      description: crop.description,
      commonNames: crop.commonNames,
      typicalYieldPerHectare: crop.typicalYieldPerHectare,
      typicalInputCostPerHectare: crop.typicalInputCostPerHectare,
      waterRequirement: crop.waterRequirement,
      soilPhMin: crop.soilPhMin,
      soilPhMax: crop.soilPhMax,
    );
  }
}
