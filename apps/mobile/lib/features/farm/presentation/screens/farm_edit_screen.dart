// QYENOS — Farm Presentation Screens: FarmEditScreen
// Loop 085: Single-screen editable form for updating existing farm parameters.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/core/widgets/qy_text_field.dart';
import 'package:qyenos/features/farm/data/utils/geohash_util.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';

class FarmEditScreen extends ConsumerStatefulWidget {
  const FarmEditScreen({super.key, required this.farm});

  final Farm farm;

  @override
  ConsumerState<FarmEditScreen> createState() => _FarmEditScreenState();
}

class _FarmEditScreenState extends ConsumerState<FarmEditScreen> {
  late TextEditingController _nameController;
  late TextEditingController _sizeController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.farm.name);
    _sizeController = TextEditingController(text: widget.farm.sizeHectares.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sizeController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    setState(() => _isLoading = true);

    final newSize = double.tryParse(_sizeController.text.trim()) ?? widget.farm.sizeHectares;
    final newGeohash = GeohashUtil.encode(widget.farm.lat, widget.farm.lng);

    final updated = widget.farm.copyWith(
      name: _nameController.text.trim(),
      sizeHectares: newSize,
      geohash: newGeohash,
      updatedAt: DateTime.now(),
    );

    await ref.read(farmsListProvider.notifier).updateFarm(updated);

    if (!mounted) return;
    setState(() => _isLoading = false);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Farm updated successfully'),
        backgroundColor: QyColors.primary800,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Farm')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(QySpacing.xl),
          child: Column(
            children: [
              QyTextField(
                controller: _nameController,
                label: 'Farm Name',
              ),
              const SizedBox(height: QySpacing.lg),
              QyTextField(
                controller: _sizeController,
                label: 'Size (Hectares)',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: QySpacing.xxxl),
              QyButton(
                label: 'Save Changes',
                isLoading: _isLoading,
                onPressed: _saveChanges,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
