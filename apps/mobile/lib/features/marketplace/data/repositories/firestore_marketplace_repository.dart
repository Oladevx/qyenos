// QYENOS — Marketplace Data: FirestoreMarketplaceRepository
// Loops 241, 249, 261, 262, 268: Data access layer for marketplace listings, saved listings, and farmer reviews.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:qyenos/features/marketplace/data/models/marketplace_listing_model.dart';
import 'package:qyenos/features/marketplace/domain/entities/farmer_review.dart';
import 'package:qyenos/features/marketplace/domain/entities/marketplace_listing.dart';

class FirestoreMarketplaceRepository {
  FirestoreMarketplaceRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Creates a marketplace listing in draft status.
  Future<void> createListing(MarketplaceListing listing) async {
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
      photoThumbnailUrls: listing.photoThumbnailUrls,
      geohash: listing.geohash,
      latitude: listing.latitude,
      longitude: listing.longitude,
      status: listing.status,
      createdAt: listing.createdAt,
      updatedAt: listing.updatedAt,
    );

    await _firestore
        .collection('marketplaceListings')
        .doc(listing.listingId)
        .set(model.toMap(), SetOptions(merge: true));
  }

  /// Publishes a draft listing.
  Future<void> publishListing(String listingId) async {
    await _firestore.collection('marketplaceListings').doc(listingId).update({
      'status': ListingStatus.published.name,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  /// Closes a listing.
  Future<void> closeListing(String listingId) async {
    await _firestore.collection('marketplaceListings').doc(listingId).update({
      'status': ListingStatus.closed.name,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  /// Fetches published listings with optional crop, certification, and text filters.
  Future<List<MarketplaceListing>> getPublishedListings({
    String? cropId,
    String? certification,
    String? searchQuery,
  }) async {
    try {
      Query query = _firestore
          .collection('marketplaceListings')
          .where('status', isEqualTo: ListingStatus.published.name);

      if (cropId != null && cropId.isNotEmpty) {
        query = query.where('cropId', isEqualTo: cropId);
      }

      final snap = await query.get();
      var docs = snap.docs
          .map((doc) => MarketplaceListingModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();

      if (certification != null && certification.isNotEmpty) {
        docs = docs.where((l) => l.certifications.contains(certification)).toList();
      }

      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        final q = searchQuery.toLowerCase();
        docs = docs
            .where((l) => l.cropName.toLowerCase().contains(q) || l.listingId.contains(q))
            .toList();
      }

      return docs;
    } catch (_) {
      return [];
    }
  }

  /// Fetches all listings belonging to a farmer.
  Future<List<MarketplaceListing>> getListingsForFarmer(String farmerUid) async {
    try {
      final snap = await _firestore
          .collection('marketplaceListings')
          .where('farmerUid', isEqualTo: farmerUid)
          .get();

      return snap.docs
          .map((doc) => MarketplaceListingModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Saves / favorites a listing for a buyer.
  Future<void> saveListing(String buyerUid, String listingId) async {
    await _firestore
        .collection('savedListings')
        .doc(buyerUid)
        .collection('saved')
        .doc(listingId)
        .set({'savedAt': DateTime.now().toIso8601String()});
  }

  /// Un-favorites a listing.
  Future<void> unsaveListing(String buyerUid, String listingId) async {
    await _firestore
        .collection('savedListings')
        .doc(buyerUid)
        .collection('saved')
        .doc(listingId)
        .delete();
  }

  /// Fetches all saved listing IDs for a buyer.
  Future<List<String>> getSavedListingIds(String buyerUid) async {
    try {
      final snap = await _firestore
          .collection('savedListings')
          .doc(buyerUid)
          .collection('saved')
          .get();
      return snap.docs.map((doc) => doc.id).toList();
    } catch (_) {
      return [];
    }
  }

  /// Fetches farmer reviews.
  Future<List<FarmerReview>> getFarmerReviews(String farmerUid) async {
    try {
      final snap = await _firestore
          .collection('farmerReviews')
          .doc(farmerUid)
          .collection('reviews')
          .orderBy('createdAt', descending: true)
          .get();

      return snap.docs
          .map((doc) => FarmerReview.fromMap(doc.data(), doc.id))
          .toList();
    } catch (_) {
      return [];
    }
  }
}
