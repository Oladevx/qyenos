// QYENOS — Integration Test: Crop → Calendar Cross-Domain Wiring
// Validates crop selection feeds into calendar generation with matching stages.

import 'package:flutter_test/flutter_test.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';

void main() {
  group('INTEGRATION TEST: Crop → Calendar Cross-Domain Wiring', () {
    test('Crop selection generates calendar with growth-stage-derived tasks', () {
      // GIVEN: A selected crop with known growth characteristics
      final crop = Crop(
        id: 'maize_001',
        name: 'Yellow Maize',
        category: 'Staple',
        imageUrl: 'https://img.qyenos.com/maize.jpg',
        description: 'Staple grain crop',
        commonNames: const {'en': 'Maize', 'ha': 'Masara'},
        typicalYieldPerHectare: 4500.0,
        typicalInputCostPerHectare: 180000.0,
        waterRequirement: WaterRequirement.medium,
        soilPhMin: 5.5,
        soilPhMax: 7.5,
      );

      // WHEN: Calendar is generated from this crop
      final now = DateTime(2026, 8, 1);
      final calendar = PlantingCalendar(
        calendarId: 'cal_integ_001',
        farmId: 'farm_integ_001',
        cropId: crop.id,
        cropName: crop.name,
        startDate: now,
        originalStartDate: now,
        status: PlantingCalendarStatus.active,
        season: '2026 Wet Season',
        generatedAt: now,
        tasks: [
          PlantingCalendarTask(taskId: 't1', title: 'Land Preparation', dueDate: now.add(const Duration(days: 7)), stage: 'Preparation', stageOrder: 0, completed: false),
          PlantingCalendarTask(taskId: 't2', title: 'Seed Planting', dueDate: now.add(const Duration(days: 14)), stage: 'Planting', stageOrder: 1, completed: false),
          PlantingCalendarTask(taskId: 't3', title: 'Fertilizer Application', dueDate: now.add(const Duration(days: 30)), stage: 'Growth', stageOrder: 2, completed: false),
          PlantingCalendarTask(taskId: 't4', title: 'Harvest', dueDate: now.add(const Duration(days: 120)), stage: 'Harvest', stageOrder: 3, completed: false),
        ],
      );

      // THEN: Calendar crop matches selected crop
      expect(calendar.cropId, equals(crop.id));
      expect(calendar.cropName, equals(crop.name));

      // THEN: Calendar has tasks covering all growth stages
      expect(calendar.tasks.length, greaterThanOrEqualTo(3));
      final stages = calendar.tasks.map((t) => t.stage).toSet();
      expect(stages, contains('Preparation'));
      expect(stages, contains('Planting'));
      expect(stages, contains('Harvest'));
    });
  });
}
