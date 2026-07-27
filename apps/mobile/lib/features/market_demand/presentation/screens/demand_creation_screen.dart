// QYENOS — Demand Creation Screen (Buyer Flow)
// Loop 197 & 213: Draft-then-publish demand creation with structured quality inputs.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/market_demand/domain/entities/buyer_demand.dart';
import 'package:qyenos/features/market_demand/presentation/providers/market_demand_providers.dart';

class DemandCreationScreen extends ConsumerStatefulWidget {
  const DemandCreationScreen({super.key});

  @override
  ConsumerState<DemandCreationScreen> createState() => _DemandCreationScreenState();
}

class _DemandCreationScreenState extends ConsumerState<DemandCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  String _selectedCrop = 'Maize';
  String _cropId = 'maize';
  final _quantityController = TextEditingController(text: '5000');
  final _priceController = TextEditingController(text: '450');
  final _notesController = TextEditingController();

  String _selectedGrade = 'Grade A';
  bool _certificationRequired = false;
  DateTime _startDate = DateTime.now().add(const Duration(days: 14));
  DateTime _endDate = DateTime.now().add(const Duration(days: 45));
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Buyer Demand'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Specify Produce & Volume Needed',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: QyColors.neutral900,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your request will be saved as a draft. You can review before publishing live to local farmers.',
                  style: TextStyle(fontSize: 13, color: QyColors.neutral600),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedCrop,
                  decoration: const InputDecoration(
                    labelText: 'Crop Type',
                    prefixIcon: Icon(Icons.eco_rounded),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Maize', child: Text('🌽 Maize')),
                    DropdownMenuItem(value: 'Rice', child: Text('🌾 Rice')),
                    DropdownMenuItem(value: 'Cassava', child: Text('🍠 Cassava')),
                    DropdownMenuItem(value: 'Tomato', child: Text('🍅 Tomato')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() {
                        _selectedCrop = val;
                        _cropId = val.toLowerCase();
                      });
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Quantity Needed (kg)',
                    prefixIcon: Icon(Icons.scale_rounded),
                  ),
                  validator: (val) {
                    if (val == null || double.tryParse(val) == null) {
                      return 'Enter a valid quantity in kg';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Offering Price per kg (₦)',
                    prefixIcon: Icon(Icons.payments_rounded),
                  ),
                  validator: (val) {
                    if (val == null || double.tryParse(val) == null) {
                      return 'Enter a valid price per kg';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  'Quality Requirements',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: QyColors.neutral900,
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedGrade,
                  decoration: const InputDecoration(labelText: 'Quality Grade'),
                  items: const [
                    DropdownMenuItem(value: 'Grade A', child: Text('Grade A (Premium)')),
                    DropdownMenuItem(value: 'Grade B', child: Text('Grade B (Standard)')),
                    DropdownMenuItem(value: 'Any', child: Text('Any Quality Grade')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedGrade = val);
                  },
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  title: const Text('Require Organic / GAP Certification'),
                  value: _certificationRequired,
                  onChanged: (val) => setState(() => _certificationRequired = val),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Additional Quality Notes (Optional)',
                    hintText: 'e.g. Moisture content below 14%, clean bags',
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: QyColors.primary900,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline_rounded),
                    label: Text(_isSaving ? 'Creating Draft...' : 'Save Draft & Review'),
                    onPressed: _isSaving ? null : _saveDraft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveDraft() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final authState = ref.read(authStateProvider);
    final user = authState.value;
    final buyerUid = user?.uid ?? 'dev-buyer-1';

    final createUseCase = ref.read(createDemandUseCaseProvider);
    final publishUseCase = ref.read(publishDemandUseCaseProvider);

    final demand = BuyerDemand(
      demandId: '',
      buyerUid: buyerUid,
      cropId: _cropId,
      cropName: _selectedCrop,
      quantityKg: double.parse(_quantityController.text),
      pricePerKg: double.parse(_priceController.text),
      pickupLocation: const PickupLocation(
        lat: 9.0765,
        lng: 7.3986,
        geohash: 's301234',
        address: 'Central Grain Market, Abuja',
      ),
      harvestWindowStart: _startDate,
      harvestWindowEnd: _endDate,
      status: DemandStatus.draft,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      qualityRequirements: QualityRequirements(
        grade: _selectedGrade,
        certificationRequired: _certificationRequired,
        notes: _notesController.text,
      ),
    );

    final result = await createUseCase.execute(demand);
    if (!mounted) return;

    result.fold(
      (failure) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving draft: ${failure.message}')),
        );
      },
      (created) async {
        // Show publish confirmation dialog
        final shouldPublish = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Publish Demand Live?'),
            content: Text(
              'Your demand for ${created.quantityKg.toInt()}kg of ${created.cropName} '
              'is saved as a draft. Would you like to publish it live to local farmers now?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Keep Draft'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: QyColors.primary900, foregroundColor: Colors.white),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Publish Live'),
              ),
            ],
          ),
        );

        if (shouldPublish == true) {
          await publishUseCase.execute(created.demandId);
        }

        if (mounted) {
          context.pop();
        }
      },
    );
  }
}
