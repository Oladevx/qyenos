// QYENOS — Shared Widgets: QyCard
// Glass-morphism-inspired card with optional AI insight badge.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

/// QYENOS standard card. Supports an optional [xAiInsight] badge
/// that appears when the card content was generated or ranked by AI.
class QyCard extends StatelessWidget {
  const QyCard({
    super.key,
    required this.child,
    this.padding,
    this.xAiInsight,
    this.onTap,
    this.margin,
    this.borderRadius,
    this.backgroundColor,
    this.showShadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final String? xAiInsight;     // AI-generated insight label
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Color? backgroundColor;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = backgroundColor ??
        (isDark ? QyColors.cardDark : QyColors.cardLight);
    final radius = borderRadius ?? QyRadius.lgAll;

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: radius,
        boxShadow: showShadow ? QyShadow.card : null,
        border: Border.all(
          color: isDark ? QyColors.neutral700 : QyColors.neutral100,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Main content
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: radius,
              child: Padding(
                padding: padding ??
                    const EdgeInsets.all(QySpacing.lg),
                child: child,
              ),
            ),
          ),

          // AI Insight badge
          if (xAiInsight != null)
            Positioned(
              top: QySpacing.sm,
              right: QySpacing.sm,
              child: _AiInsightBadge(label: xAiInsight!),
            ),
        ],
      ),
    );
  }
}

class _AiInsightBadge extends StatelessWidget {
  const _AiInsightBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(
          horizontal: QySpacing.sm,
          vertical: QySpacing.xs,
        ),
        decoration: BoxDecoration(
          color: QyColors.aiGoldLight,
          borderRadius: QyRadius.fullAll,
          border: Border.all(color: QyColors.aiGold, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, size: 10, color: QyColors.aiGold),
            const SizedBox(width: 3),
            Text(
              label.toUpperCase(),
              style: QyTextStyles.aiInsight.copyWith(fontSize: 9),
            ),
          ],
        ),
      );
}

/// A horizontal stat/metric card — for dashboard KPI tiles.
class QyStatCard extends StatelessWidget {
  const QyStatCard({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.trend,
    this.trendPositive,
    this.icon,
    this.iconColor,
    this.onTap,
  });

  final String label;
  final String value;
  final String? unit;
  final String? trend;
  final bool? trendPositive;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return QyCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Container(
                  padding: const EdgeInsets.all(QySpacing.sm),
                  decoration: BoxDecoration(
                    color: (iconColor ?? QyColors.primary900).withValues(alpha: 0.1),
                    borderRadius: QyRadius.mdAll,
                  ),
                  child: Icon(
                    icon,
                    size: QyIconSize.md,
                    color: iconColor ?? QyColors.primary900,
                  ),
                ),
                const SizedBox(width: QySpacing.sm),
              ],
              Expanded(
                child: Text(
                  label,
                  style: QyTextStyles.labelMedium.copyWith(
                    color: isDark ? QyColors.neutral400 : QyColors.neutral600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: QySpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(value, style: QyTextStyles.dataMedium),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(
                    unit!,
                    style: QyTextStyles.bodySmall.copyWith(
                      color: isDark ? QyColors.neutral400 : QyColors.neutral600,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              if (trend != null)
                _TrendBadge(
                  trend: trend!,
                  positive: trendPositive ?? true,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrendBadge extends StatelessWidget {
  const _TrendBadge({required this.trend, required this.positive});

  final String trend;
  final bool positive;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: positive ? QyColors.successLight : QyColors.errorLight,
          borderRadius: QyRadius.fullAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              positive ? Icons.trending_up : Icons.trending_down,
              size: 11,
              color: positive ? QyColors.success : QyColors.error,
            ),
            const SizedBox(width: 2),
            Text(
              trend,
              style: QyTextStyles.labelSmall.copyWith(
                color: positive ? QyColors.success : QyColors.error,
              ),
            ),
          ],
        ),
      );
}
