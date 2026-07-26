// QYENOS — Core Architecture: Either + fpdart re-exports
// Re-exports fpdart's Either so the rest of the codebase only
// needs to import this file for Either/Option usage.

import 'package:fpdart/fpdart.dart';

export 'package:fpdart/fpdart.dart' show Either, Left, Right, Option, Some, None, left, right;

// Convenience extensions on Either for Riverpod compatibility

extension EitherX<L, R> on Either<L, R> {
  /// Returns true if this is a [Right] value.
  bool get isRight => fold((_) => false, (_) => true);

  /// Returns true if this is a [Left] value.
  bool get isLeft => fold((_) => true, (_) => false);

  /// Unwraps the right value or throws if Left.
  R get rightOrThrow => fold(
        (l) => throw Exception('Expected Right but got Left: $l'),
        (r) => r,
      );

  /// Unwraps the left value or throws if Right.
  L get leftOrThrow => fold(
        (l) => l,
        (r) => throw Exception('Expected Left but got Right: $r'),
      );
}
