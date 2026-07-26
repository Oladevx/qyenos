// QYENOS — Auth Presentation Widgets: QyRoleCard
// Loop 036: Selectable role card for role selection screen.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/auth/domain/models/user_role.dart';

class QyRoleCard extends StatelessWidget {
  const QyRoleCard({
    super.key,
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  final UserRole role;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(QySpacing.lg),
        decoration: BoxDecoration(
          color: isSelected ? QyColors.primary50 : Colors.white,
          borderRadius: QyRadius.lgAll,
          border: Border.all(
            color: isSelected ? QyColors.primary700 : QyColors.neutral300,
            width: isSelected ? 2 : 1,
          ),
            boxShadow: isSelected
                ? [
                    const BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ]
                : null,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(QySpacing.md),
              decoration: BoxDecoration(
                color: isSelected ? QyColors.primary100 : QyColors.neutral100,
                shape: BoxShape.circle,
              ),
              child: Text(
                role.iconAsset,
                style: const TextStyle(fontSize: QyIconSize.lg),
              ),
            ),
            const SizedBox(width: QySpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    role.displayName,
                    style: QyTextStyles.titleMedium.copyWith(
                      color: isSelected ? QyColors.primary900 : QyColors.neutral900,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: QySpacing.xs),
                  Text(
                    role.description,
                    style: QyTextStyles.bodySmall.copyWith(
                      color: QyColors.neutral600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: QyColors.primary700,
                size: QyIconSize.lg,
              ),
          ],
        ),
      ),
    );
  }
}
