// QYENOS — Shared Widgets: SyncStatusBanner
// Shows pending offline writes count. Slides in from top when
// there are queued operations and hides when queue drains to 0.

import 'package:flutter/material.dart';

import 'package:qyenos/core/architecture/offline_queue.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class SyncStatusBanner extends StatefulWidget {
  const SyncStatusBanner({super.key, required this.child});

  final Widget child;

  @override
  State<SyncStatusBanner> createState() => _SyncStatusBannerState();
}

class _SyncStatusBannerState extends State<SyncStatusBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  int _pendingCount = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: QyDuration.normal,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _pendingCount = OfflineQueue.instance.pendingCount;
    if (_pendingCount > 0) _controller.forward();
  }

  // In a real implementation, OfflineQueue would expose a ValueNotifier/Stream
  // that this widget listens to. Stubbed here for scaffold.

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_pendingCount > 0)
          SlideTransition(
            position: _slideAnimation,
            child: SafeArea(
              child: _SyncBanner(pendingCount: _pendingCount),
            ),
          ),
      ],
    );
  }
}

class _SyncBanner extends StatelessWidget {
  const _SyncBanner({required this.pendingCount});

  final int pendingCount;

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.all(QySpacing.md),
        padding: const EdgeInsets.symmetric(
          horizontal: QySpacing.lg,
          vertical: QySpacing.sm,
        ),
        decoration: const BoxDecoration(
          color: QyColors.warning,
          borderRadius: QyRadius.lgAll,
          boxShadow: QyShadow.md,
        ),
        child: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: QySpacing.sm),
            Expanded(
              child: Text(
                '$pendingCount update${pendingCount == 1 ? '' : 's'} syncing...',
                style: QyTextStyles.labelMedium.copyWith(color: Colors.white),
              ),
            ),
          ],
        ),
      );
}

// ── Empty State ───────────────────────────────────────────────

class QyEmptyState extends StatelessWidget {
  const QyEmptyState({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(QySpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(QySpacing.xxl),
              decoration: BoxDecoration(
                color: isDark ? QyColors.neutral800 : QyColors.neutral100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon ?? Icons.inbox_outlined,
                size: QyIconSize.xxl,
                color: isDark ? QyColors.neutral500 : QyColors.neutral400,
              ),
            ),
            const SizedBox(height: QySpacing.lg),
            Text(
              title,
              style: QyTextStyles.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: QySpacing.sm),
              Text(
                subtitle!,
                style: QyTextStyles.bodyMedium.copyWith(
                  color: isDark ? QyColors.neutral400 : QyColors.neutral600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: QySpacing.xxl),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Error State ───────────────────────────────────────────────

class QyErrorState extends StatelessWidget {
  const QyErrorState({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(QySpacing.xxxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: QyIconSize.xxl,
                color: QyColors.error,
              ),
              const SizedBox(height: QySpacing.lg),
              Text(
                message,
                style: QyTextStyles.bodyMedium.copyWith(color: QyColors.error),
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: QySpacing.lg),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              ],
            ],
          ),
        ),
      );
}

// ── Loading Shimmer ───────────────────────────────────────────

class QyLoadingShimmer extends StatefulWidget {
  const QyLoadingShimmer({
    super.key,
    this.width,
    this.height = 16,
    this.borderRadius,
  });

  final double? width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  State<QyLoadingShimmer> createState() => _QyLoadingShimmerState();
}

class _QyLoadingShimmerState extends State<QyLoadingShimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? QyColors.neutral800 : QyColors.neutral200;
    final highlightColor = isDark ? QyColors.neutral700 : QyColors.neutral100;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) => Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius ?? QyRadius.smAll,
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            stops: const [0.0, 0.5, 1.0],
            transform: _SlideGradientTransform(_animation.value),
            colors: [baseColor, highlightColor, baseColor],
          ),
        ),
      ),
    );
  }
}

class _SlideGradientTransform extends GradientTransform {
  const _SlideGradientTransform(this.slidePercent);
  final double slidePercent;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * slidePercent, 0, 0);
}
