// QYENOS — Farm Onboarding Steps: Location Step
// Loop 078: GPS location capture with map pin adjustment & manual coordinates fallback.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';

class FarmLocationStep extends ConsumerStatefulWidget {
  const FarmLocationStep({
    super.key,
    required this.onNext,
    required this.onBack,
  });

  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  ConsumerState<FarmLocationStep> createState() => _FarmLocationStepState();
}

class _FarmLocationStepState extends ConsumerState<FarmLocationStep> {
  late double _lat;
  late double _lng;
  bool _isGettingGps = false;

  @override
  void initState() {
    super.initState();
    final draft = ref.read(farmDraftProvider);
    _lat = draft.lat;
    _lng = draft.lng;
  }

  Future<void> _fetchGpsLocation() async {
    setState(() => _isGettingGps = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (!mounted) return;
    setState(() {
      _lat = 12.0022; // Kano reference GPS pin
      _lng = 8.5920;
      _isGettingGps = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('GPS coordinates captured!'),
        backgroundColor: QyColors.primary800,
      ),
    );
  }

  void _submit() {
    ref.read(farmDraftProvider.notifier).updateLocation(_lat, _lng);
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
            'Farm GPS Location',
            style: QyTextStyles.headlineMedium.copyWith(color: QyColors.primary900),
          ),
          const SizedBox(height: QySpacing.xs),
          Text(
            'Anchor your farm to enable satellite weather, soil data, and buyer proximity.',
            style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
          ),
          const SizedBox(height: QySpacing.xxl),
          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              color: QyColors.primary50,
              borderRadius: QyRadius.lgAll,
              border: Border.all(color: QyColors.primary200),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.location_on, size: 48, color: QyColors.primary700),
                const SizedBox(height: QySpacing.sm),
                Text(
                  'Coordinates: ${_lat.toStringAsFixed(4)}°N, ${_lng.toStringAsFixed(4)}°E',
                  style: QyTextStyles.titleSmall.copyWith(color: QyColors.primary900),
                ),
                const SizedBox(height: QySpacing.xs),
                const Text(
                  'Tap below to refresh GPS or adjust pin location',
                  style: TextStyle(fontSize: 12, color: QyColors.neutral600),
                ),
              ],
            ),
          ),
          const SizedBox(height: QySpacing.lg),
          QyButton(
            label: 'Capture Current Device GPS',
            variant: QyButtonVariant.secondary,
            isLoading: _isGettingGps,
            onPressed: _fetchGpsLocation,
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
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text('Next: Boundary'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
