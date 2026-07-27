// QYENOS — Crop Start Date Picker Screen
// Loops 178, 189: Crop selection + start date picker with planting window validation.

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/planting_calendar/presentation/providers/planting_calendar_providers.dart';
import 'package:qyenos/features/planting_calendar/presentation/widgets/planting_window_warning_banner.dart';

// Representative crops list — augmented by real Firestore data in production.
const _kAvailableCrops = [
  ('maize', 'Maize 🌽'),
  ('rice', 'Rice 🌾'),
  ('cassava', 'Cassava 🥔'),
  ('yam', 'Yam 🍠'),
  ('tomato', 'Tomato 🍅'),
  ('soybean', 'Soybean 🫘'),
  ('groundnut', 'Groundnut 🥜'),
  ('sorghum', 'Sorghum'),
];

class CropStartDatePickerScreen extends ConsumerStatefulWidget {
  const CropStartDatePickerScreen({super.key, required this.farmId});

  final String farmId;

  @override
  ConsumerState<CropStartDatePickerScreen> createState() =>
      _CropStartDatePickerScreenState();
}

class _CropStartDatePickerScreenState
    extends ConsumerState<CropStartDatePickerScreen> {
  String? _selectedCropId;
  String? _selectedCropName;
  DateTime? _selectedDate;
  bool _showWindowWarning = false;
  bool _isGenerating = false;
  String? _errorMessage;

  bool _isDateOutsideWindow(DateTime date, String cropId) {
    // Simplified window check — in production reads from cropCalendars Firestore doc.
    // Maize: March–June; Rice: April–July; Cassava: year-round
    final month = date.month;
    return switch (cropId) {
      'maize' => month < 3 || month > 6,
      'rice' => month < 4 || month > 8,
      'soybean' => month < 5 || month > 9,
      _ => false, // other crops: no window restriction shown
    };
  }

  String _windowLabel(String cropId) => switch (cropId) {
        'maize' => 'March – June',
        'rice' => 'April – August',
        'soybean' => 'May – September',
        _ => 'Year-round',
      };

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: QyColors.primary900),
        ),
        child: child!,
      ),
      helpText: 'Select planting start date',
    );
    if (picked == null) return;

    setState(() {
      _selectedDate = picked;
      _showWindowWarning = _selectedCropId != null &&
          _isDateOutsideWindow(picked, _selectedCropId!);
    });

    if (_showWindowWarning && kDebugMode) {
      debugPrint('📊 Analytics: planting_window_warning_shown');
    }
  }

  Future<void> _generate() async {
    if (_selectedCropId == null || _selectedDate == null) return;
    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    final repo = ref.read(plantingCalendarRepositoryProvider);
    final result = await repo.generateCalendar(
      widget.farmId,
      _selectedCropId!,
      _selectedCropName ?? _selectedCropId!,
      _selectedDate!,
    );

    result.fold(
      (failure) {
        setState(() {
          _isGenerating = false;
          _errorMessage = failure.message;
        });
      },
      (calendar) {
        ref.invalidate(activeCalendarsProvider(widget.farmId));
        if (kDebugMode) {
          debugPrint(
            '📊 Analytics: planting_calendar_generated (cropId: $_selectedCropId)',
          );
        }
        if (mounted) context.pop();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final canGenerate = _selectedCropId != null && _selectedDate != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'New Planting Calendar',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 18,
            color: Color(0xFF1A1A2E),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose a crop',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCropId,
                  isExpanded: true,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  hint: const Text('Select a crop'),
                  borderRadius: BorderRadius.circular(12),
                  items: _kAvailableCrops
                      .map(
                        (crop) => DropdownMenuItem<String>(
                          value: crop.$1,
                          child: Text(crop.$2),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedCropId = val;
                      _selectedCropName = _kAvailableCrops
                          .firstWhere((c) => c.$1 == val)
                          .$2
                          .split(' ')
                          .first;
                      _showWindowWarning = _selectedDate != null &&
                          val != null &&
                          _isDateOutsideWindow(_selectedDate!, val);
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Select planting start date',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickDate,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _selectedDate != null
                        ? QyColors.primary900.withValues(alpha: 0.4)
                        : const Color(0xFFE5E7EB),
                    width: _selectedDate != null ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      color: _selectedDate != null
                          ? QyColors.primary900
                          : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _selectedDate != null
                          ? DateFormat('EEEE, MMMM d yyyy')
                              .format(_selectedDate!)
                          : 'Tap to select a date',
                      style: TextStyle(
                        fontSize: 15,
                        color: _selectedDate != null
                            ? const Color(0xFF1A1A2E)
                            : Colors.grey[500],
                        fontWeight: _selectedDate != null
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_showWindowWarning && _selectedCropId != null) ...[
              const SizedBox(height: 16),
              PlantingWindowWarningBanner(
                cropName: _selectedCropName ?? _selectedCropId!,
                windowLabel: _windowLabel(_selectedCropId!),
                chosenMonthLabel: DateFormat('MMMM').format(_selectedDate!),
                onDismiss: () {
                  setState(() => _showWindowWarning = false);
                  if (kDebugMode) {
                    debugPrint(
                      '📊 Analytics: planting_window_warning_dismissed_proceeded',
                    );
                  }
                },
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: Color(0xFFDC2626),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 32),
            if (_isGenerating) ...[
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text(
                      'Building your calendar...',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ] else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canGenerate
                        ? QyColors.primary900
                        : Colors.grey[300],
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: canGenerate ? _generate : null,
                  child: Text(
                    'Generate Calendar',
                    style: TextStyle(
                      color: canGenerate ? Colors.white : Colors.grey[600],
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
