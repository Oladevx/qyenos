// QYENOS — Soil Presentation Screens: ManualSoilEntryScreen
// Loop 131: Form for entering manual soil test lab results (pH, N/P/K, organic matter %, soil type).

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/soil/domain/entities/soil_profile.dart';
import 'package:qyenos/features/soil/presentation/providers/soil_providers.dart';

class ManualSoilEntryScreen extends ConsumerStatefulWidget {
  const ManualSoilEntryScreen({super.key});

  @override
  ConsumerState<ManualSoilEntryScreen> createState() => _ManualSoilEntryScreenState();
}

class _ManualSoilEntryScreenState extends ConsumerState<ManualSoilEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phController = TextEditingController(text: '6.5');
  final _nController = TextEditingController(text: '45.0');
  final _pController = TextEditingController(text: '25.0');
  final _kController = TextEditingController(text: '120.0');
  final _omController = TextEditingController(text: '2.5');
  SoilType _selectedType = SoilType.loamy;
  bool _isSaving = false;

  @override
  void dispose() {
    _phController.dispose();
    _nController.dispose();
    _pController.dispose();
    _kController.dispose();
    _omController.dispose();
    super.dispose();
  }

  Future<void> _saveLabResults() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final ph = double.tryParse(_phController.text) ?? 6.5;
    final n = double.tryParse(_nController.text) ?? 45.0;
    final p = double.tryParse(_pController.text) ?? 25.0;
    final k = double.tryParse(_kController.text) ?? 120.0;
    final om = double.tryParse(_omController.text) ?? 2.5;

    final profile = SoilProfile(
      farmId: 'dev-farm-1',
      source: SoilSource.manual,
      ph: ph,
      nitrogenPpm: n,
      phosphorusPpm: p,
      potassiumPpm: k,
      organicMatterPercent: om,
      soilType: _selectedType,
      updatedAt: DateTime.now(),
    );

    await ref.read(soilProfileProvider.notifier).updateProfile(profile);

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Manual soil lab results saved successfully')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enter Soil Test Results'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(QySpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lab Soil Test Entry',
                  style: QyTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: QySpacing.xs),
                Text(
                  'Enter values from your soil lab test report for precise agronomic recommendations.',
                  style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
                ),
                const SizedBox(height: QySpacing.xxl),

                TextFormField(
                  controller: _phController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Soil pH (3.0 – 10.0)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) {
                    final d = double.tryParse(val ?? '');
                    if (d == null || d < 3.0 || d > 10.0) return 'Enter pH between 3.0 and 10.0';
                    return null;
                  },
                ),
                const SizedBox(height: QySpacing.lg),

                TextFormField(
                  controller: _nController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nitrogen N (ppm)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => double.tryParse(val ?? '') == null ? 'Enter valid number' : null,
                ),
                const SizedBox(height: QySpacing.lg),

                TextFormField(
                  controller: _pController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Phosphorus P (ppm)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => double.tryParse(val ?? '') == null ? 'Enter valid number' : null,
                ),
                const SizedBox(height: QySpacing.lg),

                TextFormField(
                  controller: _kController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Potassium K (ppm)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => double.tryParse(val ?? '') == null ? 'Enter valid number' : null,
                ),
                const SizedBox(height: QySpacing.lg),

                TextFormField(
                  controller: _omController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Organic Matter (%)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (val) => double.tryParse(val ?? '') == null ? 'Enter valid percentage' : null,
                ),
                const SizedBox(height: QySpacing.lg),

                DropdownButtonFormField<SoilType>(
                  value: _selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Primary Soil Type',
                    border: OutlineInputBorder(),
                  ),
                  items: SoilType.values.map((t) {
                    return DropdownMenuItem(
                      value: t,
                      child: Text(t.displayName),
                    );
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedType = val);
                  },
                ),
                const SizedBox(height: QySpacing.xxxl),

                QyButton(
                  label: 'Save Soil Profile',
                  isLoading: _isSaving,
                  onPressed: _saveLabResults,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
