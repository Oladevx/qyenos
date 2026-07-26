// QYENOS — Buyer Presentation Screens: BuyerProfileEditScreen
// Loop 110: Single-screen form for ongoing edits to buyer profile, location, and sourcing radius.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_profile.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_type.dart';
import 'package:qyenos/features/buyer/presentation/providers/buyer_providers.dart';
import 'package:qyenos/features/farm/data/utils/geohash_util.dart';

class BuyerProfileEditScreen extends ConsumerStatefulWidget {
  const BuyerProfileEditScreen({super.key});

  @override
  ConsumerState<BuyerProfileEditScreen> createState() => _BuyerProfileEditScreenState();
}

class _BuyerProfileEditScreenState extends ConsumerState<BuyerProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _regController;
  late TextEditingController _contactController;
  late BuyerType _selectedType;
  late double _lat;
  late double _lng;
  late double _radiusKm;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(buyerProfileProvider).value;
    _nameController = TextEditingController(text: profile?.businessName ?? '');
    _descController = TextEditingController(text: profile?.businessDescription ?? '');
    _regController = TextEditingController(text: profile?.registrationNumber ?? '');
    _contactController = TextEditingController(text: profile?.primaryContactName ?? '');
    _selectedType = profile?.type ?? BuyerType.supermarket;
    _lat = profile?.lat ?? 9.0765;
    _lng = profile?.lng ?? 7.3986;
    _radiusKm = profile?.sourcingRadiusKm ?? 50.0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _regController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    // Loop 110 edge case: recalculate geohash when location coordinates change
    final geohash = GeohashUtil.encode(_lat, _lng, precision: 7);
    final existingProfile = ref.read(buyerProfileProvider).value;

    final updatedProfile = (existingProfile ??
            BuyerProfile(
              uid: 'dev-authenticated-user',
              type: _selectedType,
              businessName: _nameController.text.trim(),
              lat: _lat,
              lng: _lng,
              sourcingRadiusKm: _radiusKm,
              geohash: geohash,
            ))
        .copyWith(
      type: _selectedType,
      businessName: _nameController.text.trim(),
      businessDescription: _descController.text.trim().isNotEmpty ? _descController.text.trim() : null,
      registrationNumber: _regController.text.trim().isNotEmpty ? _regController.text.trim() : null,
      primaryContactName: _contactController.text.trim().isNotEmpty ? _contactController.text.trim() : null,
      lat: _lat,
      lng: _lng,
      sourcingRadiusKm: _radiusKm,
      geohash: geohash,
      updatedAt: DateTime.now(),
    );

    await ref.read(buyerProfileProvider.notifier).updateProfile(updatedProfile);

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Buyer profile updated successfully')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Business Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(QySpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Business Name *',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Enter business name' : null,
                ),
                const SizedBox(height: QySpacing.lg),
                DropdownButtonFormField<BuyerType>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Business Category',
                    border: OutlineInputBorder(),
                  ),
                  items: BuyerType.values.map((t) {
                    return DropdownMenuItem(
                      value: t,
                      child: Text(t.displayName),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedType = val);
                  },
                ),
                const SizedBox(height: QySpacing.lg),
                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Business Description',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: QySpacing.lg),
                TextFormField(
                  controller: _regController,
                  decoration: const InputDecoration(
                    labelText: 'Registration Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: QySpacing.lg),
                TextFormField(
                  controller: _contactController,
                  decoration: const InputDecoration(
                    labelText: 'Primary Contact Person',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: QySpacing.xl),
                Text(
                  'Sourcing Radius: ${_radiusKm.toInt()} km',
                  style: QyTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                ),
                Slider(
                  value: _radiusKm,
                  min: 10.0,
                  max: 500.0,
                  divisions: 49,
                  label: '${_radiusKm.toInt()} km',
                  onChanged: (val) => setState(() => _radiusKm = val),
                ),
                const SizedBox(height: QySpacing.xxxl),
                QyButton(
                  label: 'Save Profile Changes',
                  isLoading: _isSaving,
                  onPressed: _saveProfile,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
