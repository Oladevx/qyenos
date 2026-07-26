// QYENOS — Farm Presentation Screens: AdminFarmSearchScreen
// Loop 096: Admin-only read-only farm search and inspection utility.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/farm/domain/entities/farm_type.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';

class AdminFarmSearchScreen extends ConsumerStatefulWidget {
  const AdminFarmSearchScreen({super.key});

  @override
  ConsumerState<AdminFarmSearchScreen> createState() => _AdminFarmSearchScreenState();
}

class _AdminFarmSearchScreenState extends ConsumerState<AdminFarmSearchScreen> {
  final _searchController = TextEditingController();
  FarmType? _selectedType;
  final double _minSize = 0.0;
  double _maxSize = 100.0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final farmsAsync = ref.watch(farmsListProvider);
    final allFarms = farmsAsync.value ?? [];

    final query = _searchController.text.trim().toLowerCase();
    final filteredFarms = allFarms.where((f) {
      if (query.isNotEmpty) {
        final matchesOwner = f.ownerUid.toLowerCase().contains(query);
        final matchesName = f.name.toLowerCase().contains(query);
        final matchesCountry = f.countryCode.toLowerCase().contains(query);
        if (!matchesOwner && !matchesName && !matchesCountry) return false;
      }
      if (_selectedType != null && f.type != _selectedType) return false;
      if (f.sizeHectares < _minSize || f.sizeHectares > _maxSize) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Farm Directory'),
        backgroundColor: QyColors.neutral900,
        foregroundColor: QyColors.neutral50,
      ),
      body: Padding(
        padding: const EdgeInsets.all(QySpacing.md),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search by farm name, owner UID, or country...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: QySpacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: Text(_selectedType == null ? 'All Types' : _selectedType!.displayName),
                    selected: _selectedType != null,
                    onSelected: (_) {
                      setState(() {
                        if (_selectedType == null) {
                          _selectedType = FarmType.smallholder;
                        } else if (_selectedType == FarmType.smallholder) {
                          _selectedType = FarmType.commercial;
                        } else if (_selectedType == FarmType.commercial) {
                          _selectedType = FarmType.greenhouse;
                        } else if (_selectedType == FarmType.greenhouse) {
                          _selectedType = FarmType.livestock;
                        } else {
                          _selectedType = null;
                        }
                      });
                    },
                  ),
                  const SizedBox(width: QySpacing.xs),
                  ActionChip(
                    avatar: const Icon(Icons.tune, size: 16),
                    label: Text('Size: ${_minSize.toInt()}–${_maxSize.toInt()} Ha'),
                    onPressed: () {
                      setState(() {
                        if (_maxSize == 100.0) {
                          _maxSize = 10.0;
                        } else if (_maxSize == 10.0) {
                          _maxSize = 50.0;
                        } else {
                          _maxSize = 100.0;
                        }
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: QySpacing.md),
            Expanded(
              child: filteredFarms.isEmpty
                  ? const Center(
                      child: Text('No farms match the specified admin filter criteria.'),
                    )
                  : ListView.builder(
                      itemCount: filteredFarms.length,
                      itemBuilder: (context, index) {
                        final farm = filteredFarms[index];
                        return Card(
                          child: ListTile(
                            leading: const CircleAvatar(
                              child: Icon(Icons.admin_panel_settings),
                            ),
                            title: Text(farm.name),
                            subtitle: Text(
                              'Owner: ${farm.ownerUid}\nType: ${farm.type.displayName} | Size: ${farm.sizeHectares} Ha | Geohash: ${farm.geohash}',
                            ),
                            isThreeLine: true,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
