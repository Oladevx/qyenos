// QYENOS — Marketplace Presentation: MyListingsScreen
// Loops 261 & 266: Farmer management dashboard showing draft, published, closed, and expired listings with duplicate action.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/marketplace/domain/entities/marketplace_listing.dart';
import 'package:qyenos/features/marketplace/presentation/providers/marketplace_providers.dart';
import 'package:qyenos/features/marketplace/presentation/screens/listing_creation_screen.dart';

class MyListingsScreen extends ConsumerWidget {
  const MyListingsScreen({
    super.key,
    required this.farmId,
  });

  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingsAsync = ref.watch(myListingsProvider('dev-authenticated-user'));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Produce Listings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Create New Listing',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ListingCreationScreen(farmId: farmId)),
              );
            },
          ),
        ],
      ),
      body: listingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading listings: $err')),
        data: (listings) {
          if (listings.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.storefront_outlined, size: 64, color: QyColors.neutral400),
                  const SizedBox(height: QySpacing.md),
                  Text('No Produce Listings Yet', style: QyTextStyles.headlineSmall),
                  const SizedBox(height: QySpacing.xs),
                  Text(
                    'List produce ready for sale to reach buyers.',
                    style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
                  ),
                  const SizedBox(height: QySpacing.lg),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Create Produce Listing'),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ListingCreationScreen(farmId: farmId)),
                      );
                    },
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(QySpacing.lg),
            itemCount: listings.length,
            separatorBuilder: (_, __) => const SizedBox(height: QySpacing.md),
            itemBuilder: (ctx, i) {
              final listing = listings[i];
              return _MyListingCard(listing: listing, farmId: farmId);
            },
          );
        },
      ),
    );
  }
}

class _MyListingCard extends ConsumerWidget {
  const _MyListingCard({
    required this.listing,
    required this.farmId,
  });

  final MarketplaceListing listing;
  final String farmId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color statusColor = QyColors.success;
    if (listing.status == ListingStatus.draft) statusColor = QyColors.warning;
    if (listing.status == ListingStatus.closed) statusColor = QyColors.neutral600;
    if (listing.status == ListingStatus.expired) statusColor = QyColors.error;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: QyRadius.mdAll,
        side: BorderSide(color: QyColors.neutral200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(QySpacing.md),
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    listing.status.name.toUpperCase(),
                    style: QyTextStyles.bodySmall.copyWith(color: statusColor, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${listing.quantityKg.round()} kg @ ₦${listing.askingPricePerKg.round()}/kg • Total: ₦${listing.totalValueNgn.round()}',
              style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral700),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Duplicate Listing Action (Loop 266)
                TextButton.icon(
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Duplicate'),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ListingCreationScreen(
                          farmId: farmId,
                          initialCropId: listing.cropId,
                          initialCropName: listing.cropName,
                          initialQuantityKg: listing.quantityKg,
                          isDuplicate: true,
                        ),
                      ),
                    );
                  },
                ),
                if (listing.status == ListingStatus.published)
                  TextButton.icon(
                    icon: const Icon(Icons.close, size: 16, color: QyColors.error),
                    label: const Text('Close Listing', style: TextStyle(color: QyColors.error)),
                    onPressed: () async {
                      await ref.read(marketplaceRepoProvider).closeListing(listing.listingId);
                      ref.invalidate(myListingsProvider('dev-authenticated-user'));
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
