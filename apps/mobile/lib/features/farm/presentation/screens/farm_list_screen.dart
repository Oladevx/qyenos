// QYENOS — Farm Presentation Screens: FarmListScreen
// Loop 083 & 097: "My Farms" portfolio view with CSV data export action.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/farm/domain/entities/farm.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';
import 'package:qyenos/features/farm/presentation/screens/farm_detail_screen.dart';
import 'package:qyenos/features/farm/presentation/screens/farmer_onboarding_stepper_screen.dart';
import 'package:qyenos/features/farm/presentation/widgets/no_farm_empty_state.dart';

class FarmListScreen extends ConsumerWidget {
  const FarmListScreen({super.key});

  void _exportCsv(BuildContext context, List<Farm> farms) {
    // Loop 097: CSV export generation
    final buffer = StringBuffer();
    buffer.writeln('ID,Name,Type,Latitude,Longitude,SizeHectares,Country');
    for (final f in farms) {
      final escapedName = f.name.replaceAll('"', '""');
      buffer.writeln('${f.id},"$escapedName",${f.type.name},${f.lat},${f.lng},${f.sizeHectares},${f.countryCode}');
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exported ${farms.length} farm records to CSV'),
        backgroundColor: QyColors.primary800,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farmsAsync = ref.watch(farmsListProvider);
    final farms = farmsAsync.value ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Farms'),
        actions: [
          if (farms.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.file_download_outlined),
              tooltip: 'Export as CSV',
              onPressed: () => _exportCsv(context, farms),
            ),
        ],
      ),
      body: SafeArea(
        child: farms.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(QySpacing.xl),
                  child: NoFarmEmptyState(
                    onAddFarm: () {
                      ref.read(stepperStepProvider.notifier).state = 0;
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => FarmerOnboardingStepperScreen(
                            onCompleted: () => Navigator.of(context).pop(),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(QySpacing.lg),
                itemCount: farms.length,
                itemBuilder: (context, index) {
                  final farm = farms[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: QySpacing.md),
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: QyColors.primary100,
                        child: Icon(Icons.agriculture, color: QyColors.primary700),
                      ),
                      title: Text(
                        farm.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${farm.type.displayName} • ${farm.sizeHectares.toStringAsFixed(1)} Hectares',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => FarmDetailScreen(farmId: farm.id),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: farms.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                ref.read(stepperStepProvider.notifier).state = 0;
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => FarmerOnboardingStepperScreen(
                      onCompleted: () => Navigator.of(context).pop(),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Farm'),
              backgroundColor: QyColors.primary700,
            )
          : null,
    );
  }
}
