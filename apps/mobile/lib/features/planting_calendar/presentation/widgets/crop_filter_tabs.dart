// QYENOS — CropFilterTabs Widget
// Loop 186: Tab bar for filtering tasks when a farm has multiple active calendars.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/planting_calendar/domain/entities/planting_calendar.dart';

class CropFilterTabs extends StatelessWidget {
  const CropFilterTabs({
    super.key,
    required this.calendars,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  final List<PlantingCalendar> calendars;
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: calendars.asMap().entries.map((entry) {
          final isSelected = entry.key == selectedIndex;
          return GestureDetector(
            onTap: () => onTabSelected(entry.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(right: 8),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? QyColors.primary900
                    : QyColors.primary900.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.grass_rounded,
                    size: 14,
                    color:
                        isSelected ? Colors.white : QyColors.primary900,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    entry.value.cropName,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? Colors.white
                          : QyColors.primary900,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
