// QYENOS — Marketplace Presentation: MarketplaceProviders
// State providers for produce listings, search/filters, saved listings, and farmer reviews.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qyenos/features/marketplace/data/repositories/firestore_marketplace_repository.dart';
import 'package:qyenos/features/marketplace/domain/entities/farmer_review.dart';
import 'package:qyenos/features/marketplace/domain/entities/marketplace_listing.dart';

final marketplaceRepoProvider = Provider<FirestoreMarketplaceRepository>((ref) {
  return FirestoreMarketplaceRepository();
});

class ListingFilterState {
  const ListingFilterState({
    this.cropId,
    this.certification,
    this.searchQuery,
    this.isMapView = false,
  });

  final String? cropId;
  final String? certification;
  final String? searchQuery;
  final bool isMapView;

  ListingFilterState copyWith({
    String? cropId,
    String? certification,
    String? searchQuery,
    bool? isMapView,
    bool clearCrop = false,
    bool clearCert = false,
  }) {
    return ListingFilterState(
      cropId: clearCrop ? null : (cropId ?? this.cropId),
      certification: clearCert ? null : (certification ?? this.certification),
      searchQuery: searchQuery ?? this.searchQuery,
      isMapView: isMapView ?? this.isMapView,
    );
  }
}

final listingFilterProvider =
    StateNotifierProvider<ListingFilterNotifier, ListingFilterState>((ref) {
  return ListingFilterNotifier();
});

class ListingFilterNotifier extends StateNotifier<ListingFilterState> {
  ListingFilterNotifier() : super(const ListingFilterState());

  void setCrop(String? cropId) {
    state = state.copyWith(cropId: cropId, clearCrop: cropId == null);
  }

  void setCertification(String? cert) {
    state = state.copyWith(certification: cert, clearCert: cert == null);
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleMapView() {
    state = state.copyWith(isMapView: !state.isMapView);
  }

  void reset() {
    state = const ListingFilterState();
  }
}

final publishedListingsProvider = FutureProvider<List<MarketplaceListing>>((ref) async {
  final repo = ref.watch(marketplaceRepoProvider);
  final filter = ref.watch(listingFilterProvider);

  return repo.getPublishedListings(
    cropId: filter.cropId,
    certification: filter.certification,
    searchQuery: filter.searchQuery,
  );
});

final myListingsProvider =
    FutureProvider.family<List<MarketplaceListing>, String>((ref, farmerUid) async {
  final repo = ref.watch(marketplaceRepoProvider);
  return repo.getListingsForFarmer(farmerUid);
});

final savedListingIdsProvider =
    FutureProvider.family<List<String>, String>((ref, buyerUid) async {
  final repo = ref.watch(marketplaceRepoProvider);
  return repo.getSavedListingIds(buyerUid);
});

final farmerReviewsProvider =
    FutureProvider.family<List<FarmerReview>, String>((ref, farmerUid) async {
  final repo = ref.watch(marketplaceRepoProvider);
  return repo.getFarmerReviews(farmerUid);
});
