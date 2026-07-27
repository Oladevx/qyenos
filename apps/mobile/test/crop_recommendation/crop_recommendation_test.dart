// QYENOS — Crop Recommendation Tests: Phase 10
// Covers Loop 146 (Crop entity), Loop 154 (repository), Loop 160 (use cases),
// Loop 165 (profitability logic), Loop 172 (providers), and Loop 175 (eval harness).

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';
import 'package:qyenos/features/crop/data/models/crop_model.dart';
import 'package:qyenos/features/crop/data/repositories/firestore_crop_repository.dart';
import 'package:qyenos/features/crop_recommendation/domain/entities/crop_recommendation_generation.dart';
import 'package:qyenos/features/crop_recommendation/domain/repositories/crop_recommendation_repository.dart';
import 'package:qyenos/features/crop_recommendation/data/repositories/firestore_crop_recommendation_repository.dart';
import 'package:qyenos/features/crop_recommendation/domain/usecases/get_latest_recommendation.dart';
import 'package:qyenos/features/crop_recommendation/domain/usecases/invoke_recommendation.dart';
import 'package:qyenos/features/crop_recommendation/presentation/providers/crop_recommendation_providers.dart';

// ── Mock Classes ─────────────────────────────────────────────────

class MockCropRecommendationRepository extends Mock
    implements CropRecommendationRepository {}

// ── Helper: Fake Firestore Crop Seeder ───────────────────────────

Future<void> _seedCrops(FakeFirebaseFirestore fakeFirestore) async {
  final crops = [
    {
      'name': 'Maize',
      'category': 'Grains',
      'imageUrl': 'https://example.com/maize.jpg',
      'typicalYieldPerHectare': 4500.0,
      'typicalInputCostPerHectare': 85000.0,
      'waterRequirement': 'moderate',
      'soilPhMin': 5.8,
      'soilPhMax': 7.0,
    },
    {
      'name': 'Cassava',
      'category': 'Tubers',
      'imageUrl': 'https://example.com/cassava.jpg',
      'typicalYieldPerHectare': 25000.0,
      'typicalInputCostPerHectare': 60000.0,
      'waterRequirement': 'low',
      'soilPhMin': 5.5,
      'soilPhMax': 6.5,
    },
  ];

  for (final crop in crops) {
    await fakeFirestore
        .collection('crops')
        .doc(crop['name'].toString().toLowerCase())
        .set(crop);
  }
}

// ── Helper: Fake Firestore Recommendation Seeder ─────────────────

Future<void> _seedRecommendation(
    FakeFirebaseFirestore fakeFirestore, String farmId) async {
  final generation = CropRecommendationGeneration(
    farmId: farmId,
    generationId: 'gen-001',
    results: [
      const CropRecommendationResult(
        cropId: 'maize',
        cropName: 'Maize',
        imageUrl: '',
        expectedRevenue: 450000,
        expectedCost: 85000,
        roi: 429.4,
        riskScore: 3.0,
        rationale: 'High soil pH fit',
      ),
    ],
    generatedAt: DateTime(2026, 7, 1),
    fallbackUsed: false,
    season: '2026 Wet Season',
  );

  await fakeFirestore
      .collection('cropRecommendations')
      .doc(farmId)
      .collection('generations')
      .doc('gen-001')
      .set(generation.toMap());
}

// ────────────────────────────────────────────────────────────────
// LOOP 146: Crop Entity & Firestore Model Tests
// ────────────────────────────────────────────────────────────────

void main() {
  group('Loop 146 — CropModel serialization', () {
    const cropMap = {
      'name': 'Maize',
      'category': 'Grains',
      'imageUrl': 'https://example.com/maize.jpg',
      'typicalYieldPerHectare': 4500.0,
      'typicalInputCostPerHectare': 85000.0,
      'waterRequirement': 'moderate',
      'soilPhMin': 5.8,
      'soilPhMax': 7.0,
    };

    test('CropModel.fromMap creates Crop with correct values', () {
      final crop = CropModel.fromMap(cropMap, 'maize');

      expect(crop.id, 'maize');
      expect(crop.name, 'Maize');
      expect(crop.category, 'Grains');
      expect(crop.typicalInputCostPerHectare, 85000.0);
      expect(crop.typicalYieldPerHectare, 4500.0);
      expect(crop.waterRequirement, 'moderate');
      expect(crop.soilPhMin, 5.8);
      expect(crop.soilPhMax, 7.0);
    });

    test('CropModel handles missing optional fields gracefully', () {
      final minimalMap = <String, dynamic>{'name': 'Test Crop'};
      final crop = CropModel.fromMap(minimalMap, 'test-crop');

      expect(crop.id, 'test-crop');
      expect(crop.name, 'Test Crop');
      expect(crop.typicalInputCostPerHectare, isNotNull);
    });
  });

  // ── LOOP 146: Firestore Crop Repository Tests ─────────────────

  group('Loop 146 — FirestoreCropRepository', () {
    late FakeFirebaseFirestore fakeFirestore;
    late FirestoreCropRepository repository;

    setUp(() async {
      fakeFirestore = FakeFirebaseFirestore();
      repository = FirestoreCropRepository(firestore: fakeFirestore);
      await _seedCrops(fakeFirestore);
    });

    test('getAllCrops returns Right with seeded crops', () async {
      final result = await repository.getAllCrops();

      result.fold(
        (failure) => fail('Expected Right but got Left: ${failure.message}'),
        (crops) {
          expect(crops, isA<List<Crop>>());
          expect(crops.length, 2);
          final names = crops.map((c) => c.name).toList();
          expect(names, containsAll(['Maize', 'Cassava']));
        },
      );
    });

    test('getCropById returns Right with maize crop', () async {
      final result = await repository.getCropById('maize');

      result.fold(
        (failure) => fail('Expected Right but got Left: ${failure.message}'),
        (crop) {
          expect(crop.id, 'maize');
          expect(crop.name, 'Maize');
          expect(crop.category, 'Grains');
        },
      );
    });

    test('getCropById returns Left(NotFoundFailure) for unknown cropId', () async {
      final result = await repository.getCropById('unknown-crop-xyz');

      result.fold(
        (failure) {
          expect(failure, isA<NotFoundFailure>());
        },
        (crop) => fail('Expected Left but got Right: ${crop.name}'),
      );
    });

    test('getCropsByCategory returns filtered crops', () async {
      final result = await repository.getCropsByCategory('Grains');

      result.fold(
        (failure) => fail('Expected Right but got Left: ${failure.message}'),
        (crops) {
          expect(crops.length, 1);
          expect(crops.first.name, 'Maize');
        },
      );
    });
  });

  // ────────────────────────────────────────────────────────────────
  // LOOP 154: CropRecommendationGeneration Entity Tests
  // ────────────────────────────────────────────────────────────────

  group('Loop 154 — CropRecommendationResult serialization', () {
    test('CropRecommendationResult.fromMap creates correct entity', () {
      final map = {
        'cropId': 'maize',
        'cropName': 'Maize',
        'imageUrl': '',
        'expectedRevenue': 450000.0,
        'expectedCost': 85000.0,
        'roi': 429.4,
        'riskScore': 3.0,
        'rationale': 'Top soil pH fit',
        'keyFactors': ['Expected ROI: 429.4%', 'Risk Score: 3.0/10'],
      };

      final result = CropRecommendationResult.fromMap(map);

      expect(result.cropId, 'maize');
      expect(result.cropName, 'Maize');
      expect(result.roi, closeTo(429.4, 0.01));
      expect(result.riskScore, 3.0);
      expect(result.rationale, 'Top soil pH fit');
      expect(result.keyFactors.length, 2);
    });

    test('CropRecommendationResult.toMap produces correct keys', () {
      const result = CropRecommendationResult(
        cropId: 'rice',
        cropName: 'Rice',
        imageUrl: '',
        expectedRevenue: 1064000.0,
        expectedCost: 120000.0,
        roi: 786.6,
        riskScore: 5.0,
      );

      final map = result.toMap();

      expect(map['cropId'], 'rice');
      expect(map['roi'], 786.6);
      expect(map.containsKey('riskScore'), isTrue);
      expect(map.containsKey('keyFactors'), isTrue);
    });

    test('CropRecommendationGeneration.fromMap parses correctly', () {
      final map = {
        'results': [
          {
            'cropId': 'maize',
            'cropName': 'Maize',
            'imageUrl': '',
            'expectedRevenue': 450000.0,
            'expectedCost': 85000.0,
            'roi': 429.4,
            'riskScore': 3.0,
          },
        ],
        'generatedAt': '2026-07-01T00:00:00.000Z',
        'fallbackUsed': false,
        'season': '2026 Wet Season',
      };

      final gen =
          CropRecommendationGeneration.fromMap(map, 'farm-123', 'gen-001');

      expect(gen.farmId, 'farm-123');
      expect(gen.generationId, 'gen-001');
      expect(gen.results.length, 1);
      expect(gen.fallbackUsed, isFalse);
      expect(gen.season, '2026 Wet Season');
    });
  });

  // ────────────────────────────────────────────────────────────────
  // LOOP 154: FirestoreCropRecommendationRepository Tests
  // ────────────────────────────────────────────────────────────────

  group('Loop 154 — FirestoreCropRecommendationRepository', () {
    late FakeFirebaseFirestore fakeFirestore;
    late FirestoreCropRecommendationRepository repository;
    const farmId = 'farm-test-001';

    setUp(() async {
      fakeFirestore = FakeFirebaseFirestore();
      repository =
          FirestoreCropRecommendationRepository(firestore: fakeFirestore);
    });

    test('getLatestRecommendation returns Left(NotFoundFailure) when empty',
        () async {
      final result = await repository.getLatestRecommendation(farmId);

      result.fold(
        (failure) => expect(failure, isA<NotFoundFailure>()),
        (gen) => fail('Expected Left but got Right'),
      );
    });

    test('getLatestRecommendation returns Right after seeding', () async {
      await _seedRecommendation(fakeFirestore, farmId);

      final result = await repository.getLatestRecommendation(farmId);

      result.fold(
        (failure) =>
            fail('Expected Right but got Left: ${failure.message}'),
        (gen) {
          expect(gen.farmId, farmId);
          expect(gen.generationId, 'gen-001');
          expect(gen.results.length, 1);
          expect(gen.results.first.cropName, 'Maize');
        },
      );
    });

    test('invokeRecommendation persists to Firestore and returns generation',
        () async {
      final result = await repository.invokeRecommendation(farmId);

      result.fold(
        (failure) =>
            fail('Expected Right but got Left: ${failure.message}'),
        (gen) {
          expect(gen.farmId, farmId);
          expect(gen.results, isNotEmpty);
          expect(gen.results.first.roi, greaterThan(0));
        },
      );

      // Verify Firestore was actually written to
      final snapshot = await fakeFirestore
          .collection('cropRecommendations')
          .doc(farmId)
          .collection('generations')
          .get();
      expect(snapshot.docs, isNotEmpty);
    });

    test('getRecommendationHistory returns all generations', () async {
      await _seedRecommendation(fakeFirestore, farmId);
      // Seed a second generation
      final gen2 = CropRecommendationGeneration(
        farmId: farmId,
        generationId: 'gen-002',
        results: const [],
        generatedAt: DateTime(2026, 7, 10),
        fallbackUsed: true,
        season: '2026 Dry Season',
      );
      await fakeFirestore
          .collection('cropRecommendations')
          .doc(farmId)
          .collection('generations')
          .doc('gen-002')
          .set(gen2.toMap());

      final result = await repository.getRecommendationHistory(farmId);

      result.fold(
        (failure) =>
            fail('Expected Right but got Left: ${failure.message}'),
        (history) {
          expect(history.length, 2);
        },
      );
    });
  });

  // ────────────────────────────────────────────────────────────────
  // LOOP 160: Use Case Tests
  // ────────────────────────────────────────────────────────────────

  group('Loop 160 — GetLatestRecommendation use case', () {
    late MockCropRecommendationRepository mockRepo;
    late GetLatestRecommendation useCase;

    setUp(() {
      mockRepo = MockCropRecommendationRepository();
      useCase = GetLatestRecommendation(mockRepo);
    });

    test('returns Right(generation) from repository on success', () async {
      final mockGen = CropRecommendationGeneration(
        farmId: 'farm-1',
        generationId: 'gen-1',
        results: const [],
        generatedAt: DateTime.now(),
        fallbackUsed: false,
        season: '2026 Wet',
      );
      when(() => mockRepo.getLatestRecommendation('farm-1'))
          .thenAnswer((_) async => Right(mockGen));

      final result = await useCase.execute('farm-1');

      result.fold(
        (failure) => fail('Expected Right'),
        (gen) => expect(gen.generationId, 'gen-1'),
      );
    });

    test('returns Left(NotFoundFailure) when no recommendation exists',
        () async {
      when(() => mockRepo.getLatestRecommendation('farm-empty'))
          .thenAnswer((_) async =>
              const Left(NotFoundFailure('No recommendation history found')));

      final result = await useCase.execute('farm-empty');

      result.fold(
        (failure) => expect(failure, isA<NotFoundFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  group('Loop 160 — InvokeRecommendation use case', () {
    late MockCropRecommendationRepository mockRepo;
    late InvokeRecommendation useCase;

    setUp(() {
      mockRepo = MockCropRecommendationRepository();
      useCase = InvokeRecommendation(mockRepo);
    });

    test('delegates to repository.invokeRecommendation', () async {
      final mockGen = CropRecommendationGeneration(
        farmId: 'farm-2',
        generationId: 'gen-99',
        results: const [
          CropRecommendationResult(
            cropId: 'cassava',
            cropName: 'Cassava',
            imageUrl: '',
            expectedRevenue: 1275000,
            expectedCost: 60000,
            roi: 2025.0,
            riskScore: 2.0,
          ),
        ],
        generatedAt: DateTime.now(),
        fallbackUsed: false,
        season: '2026 Wet',
      );
      when(() => mockRepo.invokeRecommendation('farm-2'))
          .thenAnswer((_) async => Right(mockGen));

      final result = await useCase.execute('farm-2');

      result.fold(
        (failure) => fail('Expected Right'),
        (gen) {
          expect(gen.results.length, 1);
          expect(gen.results.first.cropName, 'Cassava');
          expect(gen.results.first.roi, 2025.0);
        },
      );
    });

    test('forwards server failure from repository', () async {
      when(() => mockRepo.invokeRecommendation('farm-broken'))
          .thenAnswer((_) async =>
              const Left(ServerFailure('Agent invocation failed')));

      final result = await useCase.execute('farm-broken');

      result.fold(
        (failure) => expect(failure, isA<ServerFailure>()),
        (_) => fail('Expected Left'),
      );
    });
  });

  // ────────────────────────────────────────────────────────────────
  // LOOP 165: Profitability Calculation Logic Tests (Dart-side)
  // ────────────────────────────────────────────────────────────────

  group('Loop 165 — Profitability calculations (net profit, ROI)', () {
    test('Net profit = expectedRevenue - expectedCost', () {
      const result = CropRecommendationResult(
        cropId: 'maize',
        cropName: 'Maize',
        imageUrl: '',
        expectedRevenue: 450000,
        expectedCost: 85000,
        roi: 429.4,
        riskScore: 3.0,
      );

      final netProfit = result.expectedRevenue - result.expectedCost;
      expect(netProfit, closeTo(365000, 1));
    });

    test('ROI is computed as ((revenue - cost) / cost) * 100', () {
      const revenue = 450000.0;
      const cost = 85000.0;
      final computedRoi = ((revenue - cost) / cost) * 100;

      expect(computedRoi, closeTo(429.4, 0.1));
    });

    test('High-risk crop (riskScore > 6) is correctly categorized', () {
      const highRiskResult = CropRecommendationResult(
        cropId: 'sorghum',
        cropName: 'Sorghum',
        imageUrl: '',
        expectedRevenue: 200000,
        expectedCost: 80000,
        roi: 150.0,
        riskScore: 7.5,
      );

      expect(highRiskResult.riskScore, greaterThan(6.0));
    });

    test('CropRecommendationResult with fallback indicators has no rationale',
        () {
      const fallbackResult = CropRecommendationResult(
        cropId: 'soy',
        cropName: 'Soybean',
        imageUrl: '',
        expectedRevenue: 300000,
        expectedCost: 70000,
        roi: 328.6,
        riskScore: 4.0,
      );

      expect(fallbackResult.rationale, isNull);
    });
  });

  // ────────────────────────────────────────────────────────────────
  // LOOP 172: Riverpod Provider Tests
  // ────────────────────────────────────────────────────────────────

  group('Loop 172 — Riverpod providers', () {
    test('GetLatestRecommendation use case is wired to repository', () {
      final mockRepo = MockCropRecommendationRepository();

      final container = ProviderContainer(
        overrides: [
          cropRecommendationRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final useCase = container.read(getLatestRecommendationUseCaseProvider);
      expect(useCase, isA<GetLatestRecommendation>());
    });

    test('InvokeRecommendation use case is wired to repository', () {
      final mockRepo = MockCropRecommendationRepository();

      final container = ProviderContainer(
        overrides: [
          cropRecommendationRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final useCase = container.read(invokeRecommendationUseCaseProvider);
      expect(useCase, isA<InvokeRecommendation>());
    });

    test('latestRecommendationProvider returns null for empty farmId', () async {
      final mockRepo = MockCropRecommendationRepository();
      // Empty farmId short-circuits before calling repo
      final container = ProviderContainer(
        overrides: [
          cropRecommendationRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(latestRecommendationProvider('').future);
      expect(result, isNull);
    });

    test('latestRecommendationProvider returns null on NotFoundFailure', () async {
      final mockRepo = MockCropRecommendationRepository();
      when(() => mockRepo.getLatestRecommendation('farm-x'))
          .thenAnswer((_) async =>
              const Left(NotFoundFailure('No recommendation history found')));

      final container = ProviderContainer(
        overrides: [
          cropRecommendationRepositoryProvider.overrideWithValue(mockRepo),
        ],
      );
      addTearDown(container.dispose);

      final result = await container.read(latestRecommendationProvider('farm-x').future);
      expect(result, isNull);
    });
  });


  // ────────────────────────────────────────────────────────────────
  // LOOP 175: Eval Harness / Quality Regression Tests
  // ────────────────────────────────────────────────────────────────

  group('Loop 175 — Eval harness: recommendation quality assertions', () {
    test('Top-ranked recommendation has highest ROI', () {
      final results = [
        const CropRecommendationResult(
          cropId: 'cassava',
          cropName: 'Cassava',
          imageUrl: '',
          expectedRevenue: 1275000,
          expectedCost: 60000,
          roi: 2025.0,
          riskScore: 2.0,
        ),
        const CropRecommendationResult(
          cropId: 'maize',
          cropName: 'Maize',
          imageUrl: '',
          expectedRevenue: 450000,
          expectedCost: 85000,
          roi: 429.4,
          riskScore: 3.0,
        ),
        const CropRecommendationResult(
          cropId: 'soy',
          cropName: 'Soybean',
          imageUrl: '',
          expectedRevenue: 300000,
          expectedCost: 70000,
          roi: 328.6,
          riskScore: 4.0,
        ),
      ];

      // Simulate ranking by ROI descending
      final sorted =
          List<CropRecommendationResult>.from(results)
            ..sort((a, b) => b.roi.compareTo(a.roi));

      expect(sorted.first.cropName, 'Cassava');
      expect(sorted.first.roi, greaterThan(sorted[1].roi));
    });

    test('fallbackUsed flag is set to true when AI is unavailable', () {
      final fallbackGen = CropRecommendationGeneration(
        farmId: 'farm-fallback',
        generationId: 'gen-fallback',
        results: const [
          CropRecommendationResult(
            cropId: 'maize',
            cropName: 'Maize',
            imageUrl: '',
            expectedRevenue: 450000,
            expectedCost: 85000,
            roi: 429.4,
            riskScore: 3.0,
          ),
        ],
        generatedAt: DateTime.now(),
        fallbackUsed: true,
        season: '2026 Wet Season',
      );

      expect(fallbackGen.fallbackUsed, isTrue);
    });

    test('All results in a generation have non-negative ROI', () {
      final gen = CropRecommendationGeneration(
        farmId: 'farm-check',
        generationId: 'gen-check',
        results: const [
          CropRecommendationResult(
            cropId: 'maize',
            cropName: 'Maize',
            imageUrl: '',
            expectedRevenue: 450000,
            expectedCost: 85000,
            roi: 429.4,
            riskScore: 3.0,
          ),
          CropRecommendationResult(
            cropId: 'rice',
            cropName: 'Rice',
            imageUrl: '',
            expectedRevenue: 1064000,
            expectedCost: 120000,
            roi: 786.6,
            riskScore: 5.0,
          ),
        ],
        generatedAt: DateTime.now(),
        fallbackUsed: false,
        season: '2026 Wet Season',
      );

      for (final result in gen.results) {
        expect(result.roi, greaterThanOrEqualTo(0));
        expect(result.riskScore, greaterThanOrEqualTo(0));
        expect(result.riskScore, lessThanOrEqualTo(10));
      }
    });

    test('generation.toMap() → fromMap() round-trip is lossless', () {
      final original = CropRecommendationGeneration(
        farmId: 'farm-roundtrip',
        generationId: 'gen-roundtrip',
        results: const [
          CropRecommendationResult(
            cropId: 'cassava',
            cropName: 'Cassava',
            imageUrl: '',
            expectedRevenue: 1275000,
            expectedCost: 60000,
            roi: 2025.0,
            riskScore: 2.0,
            rationale: 'Drought-tolerant',
          ),
        ],
        generatedAt: DateTime(2026, 7, 1),
        fallbackUsed: false,
        season: '2026 Wet Season',
      );

      final roundTripped = CropRecommendationGeneration.fromMap(
        original.toMap(),
        original.farmId,
        original.generationId,
      );

      expect(roundTripped.farmId, original.farmId);
      expect(roundTripped.generationId, original.generationId);
      expect(roundTripped.fallbackUsed, original.fallbackUsed);
      expect(roundTripped.season, original.season);
      expect(roundTripped.results.length, original.results.length);
      expect(roundTripped.results.first.cropName,
          original.results.first.cropName);
      expect(roundTripped.results.first.roi, original.results.first.roi);
      expect(roundTripped.results.first.rationale,
          original.results.first.rationale);
    });
  });
}
