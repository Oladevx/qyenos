// QYENOS — Core Architecture: Failure Hierarchy
// Sealed class hierarchy for all domain-level failures.
// Pure Dart — no Flutter, no Firebase imports.

/// Base sealed class for all application failures.
/// Use [Either<Failure, T>] as the return type of repository calls.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

// ── Infrastructure Failures ──────────────────────────────────

/// A failure originating from a remote server or API call.
final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;
}

/// A failure originating from the local cache (Isar/Hive).
final class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// A failure caused by lack of network connectivity.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}

// ── Auth Failures ────────────────────────────────────────────

/// A failure from Firebase Authentication.
final class AuthFailure extends Failure {
  const AuthFailure(super.message, {this.code});

  /// Firebase Auth error code (e.g. 'invalid-verification-code').
  final String? code;
}

/// The user session has expired or is invalid.
final class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure()
      : super('Your session has expired. Please sign in again.');
}

// ── Domain / Validation Failures ────────────────────────────

/// Input failed validation before reaching the repository.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.field});

  /// The name of the field that failed validation.
  final String? field;
}

/// The requested resource was not found.
final class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// The user does not have permission to perform this action.
final class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Permission denied']);
}

// ── AI Agent Failures ────────────────────────────────────────

/// The AI agent call failed; fallback was used.
final class AgentFailure extends Failure {
  const AgentFailure(super.message, {required this.agentType, this.fallbackUsed = false});

  final String agentType;
  final bool fallbackUsed;
}

/// The AI agent timed out (>8s) and fallback was invoked.
final class AgentTimeoutFailure extends AgentFailure {
  const AgentTimeoutFailure({required super.agentType})
      : super('Agent timed out — using fallback', fallbackUsed: true);
}

// ── Unexpected ───────────────────────────────────────────────

/// An unexpected failure with no specific category.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'An unexpected error occurred']);
}

/// Alias for [UnexpectedFailure] used in pattern matching for unknown errors.
/// Satisfies Loop 005 spec: Failure subtypes include UnknownFailure.
final class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unknown error occurred']);
}
