// QYENOS — Batch 12 Test Suite (Loop 270)
// Comprehensive test suite covering MarketplaceListing lifecycle, photo gallery manager, buyer browse screen, saved listings, farmer reviews, and explicit demand-vs-listing asymmetry regression assertions.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/marketplace/domain/entities/certification_type.dart';
import 'package:qyenos/features/marketplace/domain/entities/farmer_review.dart';
import 'package:qyenos/features/marketplace/domain/entities/marketplace_listing.dart';
import 'package:qyenos/features/marketplace/data/models/marketplace_listing_model.dart';
import 'package:qyenos/features/marketplace/presentation/widgets/photo_gallery_manager.dart';
import 'package:qyenos/features/marketplace/presentation/widgets/pricing_suggestion_card.dart';
import 'package:qyenos/features/marketplace/presentation/widgets/farmer_reputation_display.dart';
import 'package:qyenos/features/marketplace/presentation/screens/marketplace_browse_screen.dart';
import 'package:qyenos/features/marketplace/presentation/screens/listing_detail_screen.dart';

void main() {
  group('Loop 241: MarketplaceListing Data Model & Serialization Tests', () {
    test('MarketplaceListingModel serializes to and from Firestore map correctly', () {
      final listing = MarketplaceListing(
        listingId: 'list_101',
        farmerUid: 'farmer_001',
        farmId: 'farm_001',
        cropId: 'maize',
        cropName: 'Yellow Maize',
        quantityKg: 2500,
        askingPricePerKg: 180,
        harvestDate: DateTime(2026, 8, 15),
        availabilityStatus: AvailabilityStatus.available,
        certifications: const ['organic', 'gap_certified'],
        photoUrls: const ['https://example.com/photo1.jpg'],
        geohash: 's1b2c',
        latitude: 10.52,
        longitude: 7.44,
        status: ListingStatus.published,
        createdAt: DateTime(2026, 7, 28),
        updatedAt: DateTime(2026, 7, 28),
      );

      final model = MarketplaceListingModel(
        listingId: listing.listingId,
        farmerUid: listing.farmerUid,
        farmId: listing.farmId,
        cropId: listing.cropId,
        cropName: listing.cropName,
        quantityKg: listing.quantityKg,
        askingPricePerKg: listing.askingPricePerKg,
        harvestDate: listing.harvestDate,
        availabilityStatus: listing.availabilityStatus,
        certifications: listing.certifications,
        photoUrls: listing.photoUrls,
        geohash: listing.geohash,
        latitude: listing.latitude,
        longitude: listing.longitude,
        status: listing.status,
        createdAt: listing.createdAt,
        updatedAt: listing.updatedAt,
      );

      final map = model.toMap();
      expect(map['farmerUid'], 'farmer_001');
      expect(map['quantityKg'], 2500);
      expect(map['askingPricePerKg'], 180);
      expect(map['certifications'], contains('organic'));

      final restored = MarketplaceListingModel.fromMap(map, 'list_101');
      expect(restored.listingId, 'list_101');
      expect(restored.cropName, 'Yellow Maize');
      expect(restored.totalValueNgn, 450000.0);
      expect(restored.isPublished, isTrue);
    });
  });

  group('Loop 243 & 267: Photo Gallery Manager & Quality Guidance Tooltip Widget Tests', () {
    testWidgets('PhotoGalleryManager renders photo count and educational tip', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PhotoGalleryManager(
              photoUrls: const ['https://example.com/photo1.jpg'],
              onPhotosChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.textContaining('Produce Photos (1/5)'), findsOneWidget);
      expect(find.textContaining('High-quality photos taken in natural daylight'), findsOneWidget);
    });
  });

  group('Loop 265: Pricing Suggestion Card Widget Tests', () {
    testWidgets('PricingSuggestionCard renders price range accurately', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: PricingSuggestionCard(
              cropName: 'Yellow Maize',
              minPrice: 155,
              maxPrice: 210,
              hasSufficientData: true,
            ),
          ),
        ),
      );

      expect(find.textContaining('Suggested Price Range (Yellow Maize)'), findsOneWidget);
      expect(find.textContaining('₦155 – ₦210 / kg'), findsOneWidget);
    });
  });

  group('Loop 268: Farmer Reputation Display Widget Tests', () {
    testWidgets('FarmerReputationDisplay renders rating and review count', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FarmerReputationDisplay(
              rating: 4.8,
              reviewCount: 15,
            ),
          ),
        ),
      );

      expect(find.text('4.8'), findsOneWidget);
      expect(find.text(' (15)'), findsOneWidget);
    });

    testWidgets('FarmerReputationDisplay renders New Seller badge when no reviews exist', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FarmerReputationDisplay(
              rating: 0.0,
              reviewCount: 0,
            ),
          ),
        ),
      );

      expect(find.text('New Seller'), findsOneWidget);
    });
  });

  group('Loop 270: DEMAND vs LISTING Asymmetry Regression Tests', () {
    testWidgets('ListingDetailScreen displays "Contact Farmer" CTA (NOT Reserve CTA)', (tester) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final sampleListing = MarketplaceListing(
        listingId: 'list_test',
        farmerUid: 'farmer_001',
        farmId: 'farm_001',
        cropId: 'maize',
        cropName: 'Yellow Maize',
        quantityKg: 1000,
        askingPricePerKg: 180,
        harvestDate: DateTime.now(),
        photoUrls: const [],
        geohash: 's1b2c',
        latitude: 10.5,
        longitude: 7.4,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: ListingDetailScreen(listing: sampleListing),
          ),
        ),
      );
      await tester.pump();

      // Verify deliberate CTA Asymmetry: Contact Farmer CTA button is present, Reserve Supply is ABSENT
      expect(find.textContaining('Contact Farmer'), findsOneWidget);
      expect(find.textContaining('Reserve Supply'), findsNothing);
    });
  });
}
