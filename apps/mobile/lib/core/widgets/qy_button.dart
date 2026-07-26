// QYENOS — Shared Widgets: QyButton
// Primary, secondary, ghost, danger, and loading variants.
// All styling from design tokens — no hardcoded values.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

enum QyButtonVariant { primary, secondary, ghost, danger, accent }

class QyButton extends StatelessWidget {
  const QyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = QyButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.fullWidth = true,
    this.size = QyButtonSize.md,
  });

  final String label;
  final VoidCallback? onPressed;
  final QyButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final bool fullWidth;
  final QyButtonSize size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedOpacity(
      opacity: (onPressed == null && !isLoading) ? 0.5 : 1.0,
      duration: QyDuration.fast,
      child: SizedBox(
        width: fullWidth ? double.infinity : null,
        height: size == QyButtonSize.sm ? 40 : size == QyButtonSize.md ? 52 : 60,
        child: _buildButton(context, isDark),
      ),
    );
  }

  Widget _buildButton(BuildContext context, bool isDark) {
    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: _foregroundColor,
            ),
          )
        : Row(
            mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: QyIconSize.md, color: _foregroundColor),
                const SizedBox(width: QySpacing.sm),
              ],
              Text(
                label,
                style: QyTextStyles.labelLarge.copyWith(
                  fontSize: 15,
                  color: _foregroundColor,
                ),
              ),
            ],
          );

    return switch (variant) {
      QyButtonVariant.primary || QyButtonVariant.danger => _ElevatedQyButton(
          onPressed: isLoading ? null : onPressed,
          backgroundColor: _backgroundColor,
          foregroundColor: _foregroundColor,
          child: child,
        ),
      QyButtonVariant.secondary => _OutlinedQyButton(
          onPressed: isLoading ? null : onPressed,
          color: _backgroundColor,
          child: child,
        ),
      QyButtonVariant.ghost => _GhostQyButton(
          onPressed: isLoading ? null : onPressed,
          color: _backgroundColor,
          child: child,
        ),
      QyButtonVariant.accent => _ElevatedQyButton(
          onPressed: isLoading ? null : onPressed,
          backgroundColor: QyColors.accent700,
          foregroundColor: Colors.white,
          child: child,
        ),
    };
  }

  Color get _backgroundColor => switch (variant) {
        QyButtonVariant.primary => QyColors.primary900,
        QyButtonVariant.secondary => QyColors.primary900,
        QyButtonVariant.ghost => QyColors.primary900,
        QyButtonVariant.danger => QyColors.error,
        QyButtonVariant.accent => QyColors.accent700,
      };

  Color get _foregroundColor => switch (variant) {
        QyButtonVariant.primary => Colors.white,
        QyButtonVariant.secondary => QyColors.primary900,
        QyButtonVariant.ghost => QyColors.primary900,
        QyButtonVariant.danger => Colors.white,
        QyButtonVariant.accent => Colors.white,
      };
}

enum QyButtonSize { sm, md, lg }

// ── Internal button style widgets ────────────────────────────

class _ElevatedQyButton extends StatelessWidget {
  const _ElevatedQyButton({
    required this.onPressed,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final Widget child;

  @override
  Widget build(BuildContext context) => ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: QyRadius.lgAll),
          padding: EdgeInsets.zero,
        ),
        child: child,
      );
}

class _OutlinedQyButton extends StatelessWidget {
  const _OutlinedQyButton({
    required this.onPressed,
    required this.color,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color, width: 1.5),
          shape: const RoundedRectangleBorder(borderRadius: QyRadius.lgAll),
          padding: EdgeInsets.zero,
        ),
        child: child,
      );
}

class _GhostQyButton extends StatelessWidget {
  const _GhostQyButton({
    required this.onPressed,
    required this.color,
    required this.child,
  });

  final VoidCallback? onPressed;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: color,
          shape: const RoundedRectangleBorder(borderRadius: QyRadius.lgAll),
          padding: EdgeInsets.zero,
        ),
        child: child,
      );
}
