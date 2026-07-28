// QYENOS — Marketplace Presentation: SavedListingsScreen
// Loop 262: Buyer saved produce listings screen with distinct availability status indicators.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/marketplace/presentation/providers/marketplace_providers.dart';
import 'package:qyenos/features/marketplace/presentation/screens/listing_detail_screen.dart';

class SavedListingsScreen extends ConsumerWidget {
  const SavedListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedIdsAsync = ref.watch(savedListingIdsProvider('dev-authenticated-user'));
    final allListingsAsync = ref.watch(publishedListingsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Listings'),
      ),
      body: savedIdsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading saved listings: $err')),
        data: (savedIds) {
          if (savedIds.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.bookmark_border, size: 64, color: QyColors.neutral400),
                  const SizedBox(height: QySpacing.md),
                  Text('No Saved Listings', style: QyTextStyles.headlineSmall),
                  const SizedBox(height: QySpacing.xs),
                  Text(
                    'Bookmark produce listings while browsing to compare later.',
                    style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
                  ),
                ],
              ),
            );
          }

          return allListingsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text('Error: $err')),
            data: (allListings) {
              return ListView.separated(
                padding: const EdgeInsets.all(QySpacing.lg),
                itemCount: savedIds.length,
                separatorBuilder: (_, __) => const SizedBox(height: QySpacing.md),
                itemBuilder: (ctx, i) {
                  final id = savedIds[i];
                  final match = allListings.where((l) => l.listingId == id);
                  final isAvailable = match.isNotEmpty;

                  if (isAvailable) {
                    final l = match.first;
                    return Card(
                      child: ListTile(
                        leading: Image.network(
                          l.photoUrls.isNotEmpty ? l.photoUrls.first : 'https://picsum.photos/100',
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        ),
                        title: Text(l.cropName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('₦${l.askingPricePerKg.round()}/kg • ${l.quantityKg.round()} kg available'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => ListingDetailScreen(listing: l)),
                          );
                        },
                      ),
                    );
                  }

                  // Loop 249/262 requirement: Closed/expired saved items remain visible with indicator!
                  return Card(
                    color: QyColors.neutral100,
                    child: ListTile(
                      leading: const Icon(Icons.output, color: QyColors.neutral500),
                      title: Text('Produce Listing ($id)', style: const TextStyle(decoration: TextDecoration.lineThrough)),
                      subtitle: const Text('No longer available (Closed/Sold Out)'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: QyColors.neutral200, borderRadius: BorderRadius.circular(4)),
                        child: const Text('UNAVAILABLE', style: TextStyle(fontSize: 10, color: QyColors.neutral700)),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
