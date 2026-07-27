// QYENOS — TaskCompletionCheckbox Widget
// Loop 180: Optimistic toggle for task completion state.

import 'package:flutter/material.dart';

class TaskCompletionCheckbox extends StatelessWidget {
  const TaskCompletionCheckbox({
    super.key,
    required this.completed,
    required this.onToggle,
    this.color,
  });

  final bool completed;
  final ValueChanged<bool> onToggle;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? const Color(0xFF2E7D32);
    return GestureDetector(
      onTap: () => onToggle(!completed),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: completed ? activeColor : Colors.transparent,
          border: Border.all(
            color: completed ? activeColor : Colors.grey[400]!,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: completed
            ? const Icon(Icons.check, size: 14, color: Colors.white)
            : null,
      ),
    );
  }
}
