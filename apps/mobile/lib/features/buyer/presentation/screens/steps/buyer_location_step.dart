// QYENOS — Buyer Onboarding Steps: BuyerLocationStep
// Loop 106: Primary business location picker, sourcing radius slider, and geohash computation.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/buyer/presentation/providers/buyer_providers.dart';
import 'package:qyenos/features/farm/data/utils/geohash_util.dart';

class BuyerLocationStep extends ConsumerStatefulWidget {
  const BuyerLocationStep({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  ConsumerState<BuyerLocationStep> createState() => _BuyerLocationStepState();
}

class _BuyerLocationStepState extends ConsumerState<BuyerLocationStep> {
  late double _lat;
  late double _lng;
  late double _sourcingRadiusKm;
  final _latController = TextEditingController();
  final _lngController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final draft = ref.read(buyerDraftProvider);
    _lat = draft.lat;
    _lng = draft.lng;
    _sourcingRadiusKm = draft.sourcingRadiusKm;
    _latController.text = _lat.toStringAsFixed(4);
    _lngController.text = _lng.toStringAsFixed(4);
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _onSaveAndContinue() {
    final parsedLat = double.tryParse(_latController.text) ?? _lat;
    final parsedLng = double.tryParse(_lngController.text) ?? _lng;
    final geohash = GeohashUtil.encode(parsedLat, parsedLng, precision: 7);

    ref.read(buyerDraftProvider.notifier).updateLocation(
          lat: parsedLat,
          lng: parsedLng,
          sourcingRadiusKm: _sourcingRadiusKm,
          geohash: geohash,
        );
    widget.onNext();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(QySpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Location & Sourcing Radius',
            style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
          ),
          const SizedBox(height: QySpacing.xs),
          Text(
            'Specify your operating hub and how far you are willing to source produce from.',
            style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
          ),
          const SizedBox(height: QySpacing.xxl),
          Card(
            color: QyColors.primary50,
            child: Padding(
              padding: const EdgeInsets.all(QySpacing.lg),
              child: Column(
                children: [
                  const Icon(Icons.map, size: 48, color: QyColors.primary700),
                  const SizedBox(height: QySpacing.sm),
                  Text(
                    'Operating Base Location',
                    style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: QySpacing.xs),
                  Text(
                    '${_lat.toStringAsFixed(4)}° N, ${_lng.toStringAsFixed(4)}° E',
                    style: const TextStyle(color: QyColors.primary900),
                  ),
                  const SizedBox(height: QySpacing.md),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.my_location),
                    label: const Text('Detect Current GPS Location'),
                    onPressed: () {
                      setState(() {
                        _lat = 9.0765;
                        _lng = 7.3986;
                        _latController.text = '9.0765';
                        _lngController.text = '7.3986';
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Updated to Abuja GPS Location')),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: QySpacing.xl),
          Text(
            'Sourcing Radius: ${_sourcingRadiusKm.toInt()} km',
            style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            'We will match you with farmers within this geographic radius.',
            style: const TextStyle(fontSize: 12, color: QyColors.neutral600),
          ),
          Slider(
            value: _sourcingRadiusKm,
            min: 10.0,
            max: 500.0,
            divisions: 49,
            activeColor: QyColors.primary700,
            label: '${_sourcingRadiusKm.toInt()} km',
            onChanged: (val) => setState(() => _sourcingRadiusKm = val),
          ),
          const SizedBox(height: QySpacing.xxxl),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: widget.onBack,
                  child: const Text('Back'),
                ),
              ),
              const SizedBox(width: QySpacing.md),
              Expanded(
                child: QyButton(
                  label: 'Review & Confirm',
                  onPressed: _onSaveAndContinue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
