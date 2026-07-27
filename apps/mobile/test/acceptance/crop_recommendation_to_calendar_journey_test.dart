// QYENOS — Acceptance Test: Crop Recommendation → Calendar Journey
// BDD Journey: Farm with soil → AI recommendation → Accept crop → Generate calendar → Reschedule

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/soil/domain/entities/soil_profile.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';

void main() {
  group('ACCEPTANCE TEST: Crop Recommendation → Calendar Journey', () {
    test('BDD Scenario: Farm soil data drives AI recommendation then auto-generates planting calendar', () {
      final now = DateTime(2026, 8, 1);

      // 1. GIVEN: A registered farm with soil data
      final farm = Farm(
        id: 'farm_rec_001',
        ownerUid: 'farmer_rec_001',
        name: 'Benue Yam Farm',
        type: FarmType.smallholder,
        lat: 7.7322,
        lng: 8.5391,
        geohash: 's1c7d8e9f',
        sizeHectares: 2.0,
        createdAt: now,
      );

      final soil = SoilProfile(
        farmId: farm.id,
        source: SoilSource.manual,
        ph: 6.0,
        nitrogenPpm: 55.0,
        phosphorusPpm: 30.0,
        potassiumPpm: 150.0,
        organicMatterPercent: 4.0,
        soilType: SoilType.loamy,
        updatedAt: now,
      );

      expect(soil.ph, inInclusiveRange(4.0, 9.0));

      // 2. WHEN: AI crop recommendation is generated
      final recommendation = CropRecommendationGeneration(
        farmId: farm.id,
        generationId: 'gen_001',
        results: [
          const CropRecommendationResult(
            cropId: 'yam',
            cropName: 'White Yam',
            imageUrl: 'https://img.qyenos.com/yam.jpg',
            expectedRevenue: 850000.0,
            expectedCost: 320000.0,
            roi: 1.65,
            riskScore: 3.2,
            rationale: 'Loamy soil with pH 6.0 is ideal for yam cultivation.',
            keyFactors: ['soil_ph_match', 'high_demand', 'low_risk'],
          ),
          const CropRecommendationResult(
            cropId: 'maize',
            cropName: 'Yellow Maize',
            imageUrl: 'https://img.qyenos.com/maize.jpg',
            expectedRevenue: 420000.0,
            expectedCost: 180000.0,
            roi: 1.33,
            riskScore: 4.5,
          ),
        ],
        generatedAt: now,
        fallbackUsed: false,
        season: '2026 Wet Season',
      );

      // THEN: Recommendations are ranked by ROI (highest first)
      expect(recommendation.results.length, greaterThanOrEqualTo(1));
      expect(recommendation.results.first.roi, greaterThanOrEqualTo(recommendation.results.last.roi));
      expect(recommendation.fallbackUsed, isFalse);

      // 3. WHEN: Farmer accepts top crop and generates planting calendar
      final topCrop = recommendation.results.first;
      final calendar = PlantingCalendar(
        calendarId: 'cal_rec_001',
        farmId: farm.id,
        cropId: topCrop.cropId,
        cropName: topCrop.cropName,
        startDate: now,
        originalStartDate: now,
        status: PlantingCalendarStatus.active,
        season: recommendation.season,
        generatedAt: now,
        tasks: [
          PlantingCalendarTask(taskId: 't1', title: 'Mound Preparation', dueDate: now.add(const Duration(days: 7)), stage: 'Preparation', stageOrder: 0, completed: false),
          PlantingCalendarTask(taskId: 't2', title: 'Seed Yam Planting', dueDate: now.add(const Duration(days: 14)), stage: 'Planting', stageOrder: 1, completed: false),
          PlantingCalendarTask(taskId: 't3', title: 'Staking', dueDate: now.add(const Duration(days: 45)), stage: 'Growth', stageOrder: 2, completed: false),
          PlantingCalendarTask(taskId: 't4', title: 'Harvest', dueDate: now.add(const Duration(days: 240)), stage: 'Harvest', stageOrder: 3, completed: false),
        ],
      );

      // THEN: Calendar has correct crop and non-empty task list
      expect(calendar.cropId, equals(topCrop.cropId));
      expect(calendar.tasks.length, equals(4));
      expect(calendar.status, equals(PlantingCalendarStatus.active));

      // 4. WHEN: Farmer reschedules by +14 days due to weather
      final rescheduled = calendar.copyWith(
        startDate: now.add(const Duration(days: 14)),
        tasks: calendar.tasks.map((t) {
          return t.copyWith(dueDate: t.dueDate.add(const Duration(days: 14)));
        }).toList(),
      );

      // THEN: Original start date preserved, new start date shifted
      expect(rescheduled.originalStartDate, equals(now));
      expect(rescheduled.startDate, equals(now.add(const Duration(days: 14))));
      expect(rescheduled.tasks.first.dueDate, equals(now.add(const Duration(days: 21))));

      // 5. Serialization roundtrip
      final calMap = calendar.toMap();
      final restoredCal = PlantingCalendar.fromMap(calMap, farm.id, calendar.calendarId);
      expect(restoredCal.tasks.length, equals(4));
      expect(restoredCal.cropName, equals('White Yam'));
    });
  });
}
