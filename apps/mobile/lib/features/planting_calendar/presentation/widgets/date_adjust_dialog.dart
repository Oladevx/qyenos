// QYENOS — DateAdjustDialog Widget
// Loop 182: Minimal date picker dialog for adjusting a single task's due date.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class DateAdjustDialog extends StatelessWidget {
  const DateAdjustDialog({
    super.key,
    required this.taskTitle,
    required this.currentDueDate,
    required this.onConfirm,
  });

  final String taskTitle;
  final DateTime currentDueDate;
  final ValueChanged<DateTime> onConfirm;

  static Future<void> show(
    BuildContext context, {
    required String taskTitle,
    required DateTime currentDueDate,
    required ValueChanged<DateTime> onConfirm,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: currentDueDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(
            primary: QyColors.primary900,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
      helpText: 'Adjust task date',
      confirmText: 'Confirm',
      cancelText: 'Cancel',
    );

    if (picked != null && picked != currentDueDate) {
      onConfirm(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Widget version as an AlertDialog for inline use.
    return AlertDialog(
      title: const Text('Adjust Task Date'),
      content: Text(
        'Select a new due date for:\n"$taskTitle"\n\n'
        'Currently: ${DateFormat('MMM d, yyyy').format(currentDueDate)}',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: QyColors.primary900,
          ),
          onPressed: () async {
            Navigator.pop(context);
            final picked = await showDatePicker(
              context: context,
              initialDate: currentDueDate,
              firstDate:
                  DateTime.now().subtract(const Duration(days: 30)),
              lastDate: DateTime.now().add(const Duration(days: 730)),
            );
            if (picked != null) onConfirm(picked);
          },
          child: const Text(
            'Pick Date',
            style: TextStyle(color: Colors.white),
          ),
        ),
      ],
    );
  }
}
