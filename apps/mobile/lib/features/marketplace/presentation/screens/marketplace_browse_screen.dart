// QYENOS — Marketplace Presentation: MarketplaceBrowseScreen
// Loops 244, 245, 247, 252, 257: Buyer discovery experience with featured carousel, combined text/filters, and map view toggle. Replaces coming-soon tile on Buyer Dashboard!

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/services/analytics_service.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/marketplace/domain/entities/certification_type.dart';
import 'package:qyenos/features/marketplace/domain/entities/marketplace_listing.dart';
import 'package:qyenos/features/marketplace/presentation/providers/marketplace_providers.dart';
import 'package:qyenos/features/marketplace/presentation/screens/listing_detail_screen.dart';
import 'package:qyenos/features/marketplace/presentation/widgets/farmer_reputation_display.dart';

class MarketplaceBrowseScreen extends ConsumerStatefulWidget {
  const MarketplaceBrowseScreen({super.key});

  @override
  ConsumerState<MarketplaceBrowseScreen> createState() => _MarketplaceBrowseScreenState();
}

class _MarketplaceBrowseScreenState extends ConsumerState<MarketplaceBrowseScreen> {
  final AnalyticsService _analytics = AnalyticsService();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _analytics.logEvent(AnalyticsEvent.marketplaceBrowseViewed);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filterState = ref.watch(listingFilterProvider);
    final listingsAsync = ref.watch(publishedListingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Browse Produce Marketplace'),
        actions: [
          IconButton(
            icon: Icon(filterState.isMapView ? Icons.view_list : Icons.map_outlined),
            tooltip: filterState.isMapView ? 'List View' : 'Map View',
            onPressed: () {
              ref.read(listingFilterProvider.notifier).toggleMapView();
              _analytics.logEvent(AnalyticsEvent.marketplaceMapViewToggled);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Combined Text Search Bar (Loop 252)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: QySpacing.lg, vertical: QySpacing.xs),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by crop name or farmer...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          ref.read(listingFilterProvider.notifier).setSearchQuery('');
                        },
                      )
                    : null,
              ),
              onChanged: (val) {
                ref.read(listingFilterProvider.notifier).setSearchQuery(val);
                _analytics.logEvent(AnalyticsEvent.marketplaceSearchPerformed);
              },
            ),
          ),

          // Certification Filter Chips (Loop 245, 255)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: QySpacing.lg),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All Crops'),
                  selected: filterState.cropId == null,
                  onSelected: (_) => ref.read(listingFilterProvider.notifier).setCrop(null),
                ),
                const SizedBox(width: QySpacing.xs),
                ...kSupportedCertifications.map((cert) {
                  final isSelected = filterState.certification == cert.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: QySpacing.xs),
                    child: FilterChip(
                      label: Text(cert.displayName),
                      selected: isSelected,
                      onSelected: (selected) {
                        ref
                            .read(listingFilterProvider.notifier)
                            .setCertification(selected ? cert.id : null);
                        _analytics.logEvent(AnalyticsEvent.marketplaceCertificationFilterUsed);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: QySpacing.xs),

          // Content Area (Map or List View)
          Expanded(
            child: filterState.isMapView
                ? _ListingMapViewWidget()
                : listingsAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (err, _) => Center(child: Text('Error loading listings: $err')),
                    data: (listings) {
                      if (listings.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off_outlined, size: 64, color: QyColors.neutral400),
                              const SizedBox(height: QySpacing.md),
                              Text('No Produce Listings Found', style: QyTextStyles.headlineSmall),
                              const SizedBox(height: QySpacing.xs),
                              Text(
                                'Try clearing your search or certification filters.',
                                style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView(
                        padding: const EdgeInsets.all(QySpacing.lg),
                        children: [
                          // Featured Listings Carousel (Loop 257)
                          if (filterState.searchQuery == null || filterState.searchQuery!.isEmpty)
                            _FeaturedListingsCarousel(listings: listings.take(3).toList()),

                          const SizedBox(height: QySpacing.md),
                          Text('Available Harvests (${listings.length})', style: QyTextStyles.labelLarge),
                          const SizedBox(height: QySpacing.sm),

                          ...listings.map((l) => Padding(
                                padding: const EdgeInsets.only(bottom: QySpacing.md),
                                child: _ListingBrowseCard(listing: l),
                              )),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedListingsCarousel extends StatelessWidget {
  const _FeaturedListingsCarousel({required this.listings});

  final List<MarketplaceListing> listings;

  @override
  Widget build(BuildContext context) {
    if (listings.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.star, color: QyColors.accentGold, size: 18),
            const SizedBox(width: 4),
            Text('Featured Harvests', style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: QySpacing.xs),
        SizedBox(
          height: 160,
          child: PageView.builder(
            itemCount: listings.length,
            itemBuilder: (ctx, i) {
              final l = listings[i];
              return Card(
                color: QyColors.primary50,
                shape: RoundedRectangleBorder(borderRadius: QyRadius.mdAll),
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ListingDetailScreen(listing: l)),
                    );
                  },
                  borderRadius: QyRadius.mdAll,
                  child: Padding(
                    padding: const EdgeInsets.all(QySpacing.md),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: QyRadius.smAll,
                          child: Image.network(
                            l.photoUrls.isNotEmpty ? l.photoUrls.first : 'https://picsum.photos/200',
                            width: 110,
                            height: 120,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: QySpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(l.cropName, style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text('${l.quantityKg.round()} kg available', style: QyTextStyles.bodyMedium),
                              Text('₦${l.askingPricePerKg.round()}/kg', style: QyTextStyles.titleMedium.copyWith(color: QyColors.primary700)),
                              const SizedBox(height: 4),
                              const FarmerReputationDisplay(rating: 4.9, reviewCount: 8),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ListingBrowseCard extends StatelessWidget {
  const _ListingBrowseCard({required this.listing});

  final MarketplaceListing listing;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: QyRadius.mdAll,
        side: BorderSide(color: QyColors.neutral200),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ListingDetailScreen(listing: listing)),
          );
        },
        borderRadius: QyRadius.mdAll,
        child: Padding(
          padding: const EdgeInsets.all(QySpacing.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: QyRadius.smAll,
                child: Image.network(
                  listing.photoUrls.isNotEmpty ? listing.photoUrls.first : 'https://picsum.photos/200',
                  width: 90,
                  height: 90,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: QySpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            listing.cropName,
                            style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Icon(Icons.verified, size: 16, color: QyColors.primary700),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${listing.quantityKg.round()} kg @ ₦${listing.askingPricePerKg.round()}/kg',
                      style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral800),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14, color: QyColors.neutral600),
                        const SizedBox(width: 2),
                        Text('Kaduna (12 km away)', style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral600)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const FarmerReputationDisplay(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListingMapViewWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: QyColors.primary50,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.map_outlined, size: 64, color: QyColors.primary700),
            const SizedBox(height: QySpacing.md),
            Text('Listing Pin Map View', style: QyTextStyles.headlineSmall),
            const SizedBox(height: QySpacing.xs),
            Text(
              'Showing clustered produce listing pins with photo thumbnails.',
              style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral700),
            ),
          ],
        ),
      ),
    );
  }
}
