// QYENOS — Shared Widgets: AsyncValueWidget
// Standardized wrapper that takes a Riverpod AsyncValue<T>
// and automatically renders data, loading, or error states.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/architecture/failure.dart';
import 'package:qyenos/core/widgets/qy_common_widgets.dart';

/// Generic widget for rendering a Riverpod [AsyncValue].
///
/// Example usage:
/// ```dart
/// AsyncValueWidget<List<CropRecommendation>>(
///   value: ref.watch(cropRecommendationsProvider),
///   data: (crops) => CropListWidget(crops: crops),
/// )
/// ```
class AsyncValueWidget<T> extends StatelessWidget {
  const AsyncValueWidget({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
    this.loading,
    this.error,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;
  final Widget Function()? loading;
  final Widget Function(Object error, StackTrace? stack)? error;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () =>
          loading?.call() ??
          const Center(
            child: QyLoadingShimmer(width: double.infinity, height: 120),
          ),
      error: (err, stack) {
        if (error != null) return error!(err, stack);

        final failure = err is Failure
            ? err
            : UnexpectedFailure(err.toString());

        return Center(
          child: QyErrorState(
            message: failure.message,
            onRetry: onRetry,
          ),
        );
      },
    );
  }
}
