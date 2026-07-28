// QYENOS — Marketplace Presentation: ListingCreationScreen
// Loop 242, 265, 266: Farmer creation flow with planting calendar pre-fill, multi-photo gallery, and pricing guidance.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/services/analytics_service.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/marketplace/domain/entities/certification_type.dart';
import 'package:qyenos/features/marketplace/domain/entities/marketplace_listing.dart';
import 'package:qyenos/features/marketplace/presentation/providers/marketplace_providers.dart';
import 'package:qyenos/features/marketplace/presentation/widgets/photo_gallery_manager.dart';
import 'package:qyenos/features/marketplace/presentation/widgets/pricing_suggestion_card.dart';

class ListingCreationScreen extends ConsumerStatefulWidget {
  const ListingCreationScreen({
    super.key,
    required this.farmId,
    this.initialCropId,
    this.initialCropName,
    this.initialQuantityKg,
    this.isDuplicate = false,
  });

  final String farmId;
  final String? initialCropId;
  final String? initialCropName;
  final double? initialQuantityKg;
  final bool isDuplicate;

  @override
  ConsumerState<ListingCreationScreen> createState() => _ListingCreationScreenState();
}

class _ListingCreationScreenState extends ConsumerState<ListingCreationScreen> {
  final AnalyticsService _analytics = AnalyticsService();
  final _formKey = GlobalKey<FormState>();

  late String _selectedCropId;
  late String _cropName;
  late TextEditingController _quantityController;
  late TextEditingController _priceController;
  DateTime _harvestDate = DateTime.now().add(const Duration(days: 7));
  List<String> _selectedCertifications = [];
  List<String> _photoUrls = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedCropId = widget.initialCropId ?? 'maize';
    _cropName = widget.initialCropName ?? 'Maize (Yellow)';
    _quantityController = TextEditingController(text: (widget.initialQuantityKg ?? 1000).toString());
    _priceController = TextEditingController(text: '180');

    // Duplicate listing (Loop 266): photos explicitly cleared!
    if (!widget.isDuplicate) {
      _photoUrls = ['https://picsum.photos/seed/maize_sample/400/300'];
    }

    _analytics.logEvent(AnalyticsEvent.marketplaceListingDraftCreated);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isDuplicate ? 'Duplicate Produce Listing' : 'List Produce for Sale'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(QySpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Pre-fill Banner if initialized from planting calendar
              if (widget.initialCropId != null && !widget.isDuplicate)
                Container(
                  padding: const EdgeInsets.all(QySpacing.md),
                  margin: const EdgeInsets.only(bottom: QySpacing.lg),
                  decoration: BoxDecoration(
                    color: QyColors.primary50,
                    borderRadius: QyRadius.mdAll,
                    border: Border.all(color: QyColors.primary300),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_outline, color: QyColors.primary700),
                      const SizedBox(width: QySpacing.sm),
                      Expanded(
                        child: Text(
                          'Pre-filled crop details from your active Planting Calendar!',
                          style: QyTextStyles.bodySmall.copyWith(color: QyColors.primary900),
                        ),
                      ),
                    ],
                  ),
                ),

              // Crop Selection
              Text('Crop Name', style: QyTextStyles.labelLarge),
              const SizedBox(height: QySpacing.xs),
              TextFormField(
                initialValue: _cropName,
                decoration: const InputDecoration(hintText: 'e.g. Yellow Maize'),
                validator: (val) => val == null || val.isEmpty ? 'Crop name required' : null,
                onChanged: (val) => setState(() => _cropName = val),
              ),
              const SizedBox(height: QySpacing.lg),

              // Quantity (kg)
              Text('Available Quantity (kg)', style: QyTextStyles.labelLarge),
              const SizedBox(height: QySpacing.xs),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'e.g. 2500'),
                validator: (val) {
                  final p = double.tryParse(val ?? '');
                  if (p == null || p <= 0) return 'Enter a valid quantity';
                  return null;
                },
              ),
              const SizedBox(height: QySpacing.lg),

              // Pricing Guidance (Loop 265)
              PricingSuggestionCard(cropName: _cropName),
              const SizedBox(height: QySpacing.md),

              // Asking Price (NGN/kg)
              Text('Asking Price (NGN/kg)', style: QyTextStyles.labelLarge),
              const SizedBox(height: QySpacing.xs),
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'e.g. 180'),
                validator: (val) {
                  final p = double.tryParse(val ?? '');
                  if (p == null || p <= 0) return 'Enter a valid price';
                  return null;
                },
              ),
              const SizedBox(height: QySpacing.lg),

              // Harvest Date Picker
              Text('Harvest Date', style: QyTextStyles.labelLarge),
              const SizedBox(height: QySpacing.xs),
              InkWell(
                onTap: _selectHarvestDate,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: QySpacing.md, vertical: QySpacing.md),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: QyRadius.mdAll,
                    border: Border.all(color: QyColors.neutral300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_harvestDate.year}-${_harvestDate.month.toString().padLeft(2, '0')}-${_harvestDate.day.toString().padLeft(2, '0')}',
                        style: QyTextStyles.bodyLarge,
                      ),
                      const Icon(Icons.calendar_month, color: QyColors.primary700),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: QySpacing.lg),

              // Certification Multi-Select (Loop 245, 255)
              Text('Certifications (Optional)', style: QyTextStyles.labelLarge),
              const SizedBox(height: QySpacing.xs),
              Wrap(
                spacing: QySpacing.xs,
                children: kSupportedCertifications.map((c) {
                  final isSelected = _selectedCertifications.contains(c.id);
                  return FilterChip(
                    label: Text(c.displayName),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedCertifications.add(c.id);
                        } else {
                          _selectedCertifications.remove(c.id);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: QySpacing.lg),

              // Photo Gallery Uploader (Loop 243, 267)
              PhotoGalleryManager(
                photoUrls: _photoUrls,
                onPhotosChanged: (photos) => setState(() => _photoUrls = photos),
              ),
              const SizedBox(height: QySpacing.xxl),

              // Submit & Publish CTA
              QyButton(
                label: 'Publish Listing',
                isLoading: _isLoading,
                onPressed: _publishListing,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectHarvestDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _harvestDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _harvestDate = picked);
    }
  }

  Future<void> _publishListing() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final listingId = 'list_${DateTime.now().millisecondsSinceEpoch}';
      final listing = MarketplaceListing(
        listingId: listingId,
        farmerUid: 'dev-authenticated-user',
        farmId: widget.farmId,
        cropId: _selectedCropId,
        cropName: _cropName,
        quantityKg: double.parse(_quantityController.text.trim()),
        askingPricePerKg: double.parse(_priceController.text.trim()),
        harvestDate: _harvestDate,
        certifications: _selectedCertifications,
        photoUrls: _photoUrls,
        geohash: 's1b2c',
        latitude: 10.52,
        longitude: 7.44,
        status: ListingStatus.published,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(marketplaceRepoProvider);
      await repo.createListing(listing);
      _analytics.logEvent(AnalyticsEvent.marketplaceListingPublished);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produce listing published live!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to publish listing: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
