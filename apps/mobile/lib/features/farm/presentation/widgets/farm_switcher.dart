// QYENOS — Farm Presentation Widgets: FarmSwitcher
// Loop 087: Active farm switcher dropdown/selector for multi-farm users.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/farm/presentation/providers/farm_providers.dart';

class FarmSwitcher extends ConsumerWidget {
  const FarmSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeFarmId = ref.watch(activeFarmIdProvider);
    final farmsAsync = ref.watch(farmsListProvider);
    final farms = farmsAsync.value ?? [];

    if (farms.isEmpty) return const SizedBox.shrink();

    final selectedId = activeFarmId ?? farms.first.id;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: QySpacing.md, vertical: QySpacing.xs),
      decoration: BoxDecoration(
        color: QyColors.primary100,
        borderRadius: QyRadius.fullAll,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedId,
          icon: const Icon(Icons.keyboard_arrow_down, color: QyColors.primary700),
          items: farms.map((f) {
            return DropdownMenuItem<String>(
              value: f.id,
              child: Row(
                children: [
                  const Icon(Icons.agriculture, size: 16, color: QyColors.primary700),
                  const SizedBox(width: 6),
                  Text(
                    f.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: QyColors.primary900,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (newId) {
            if (newId != null) {
              ref.read(activeFarmIdProvider.notifier).state = newId;
            }
          },
        ),
      ),
    );
  }
}
