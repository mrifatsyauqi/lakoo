import 'package:equatable/equatable.dart';

/// Typed application errors surfaced to the UI as user-friendly state.
///
/// Mirrors the error taxonomy defined in ARCHITECTURE_LAKOO_v2.0.md SS44 and
/// API_SPEC_LAKOO_v2.0.md SS9. Never expose stack traces or raw provider
/// payloads through [message] -- see SECURITY_LAKOO_v2.0.md SS12.
sealed class AppError extends Equatable {
  const AppError(this.message, {this.cause});

  /// User-facing, non-technical message. Safe to render directly.
  final String message;

  /// The original error/exception, kept for logging only -- never render it.
  ///
  /// Excluded from [props]: two errors with the same [runtimeType] and
  /// [message] are logically equal for UI/state comparison regardless of
  /// which underlying exception caused them.
  final Object? cause;

  @override
  List<Object?> get props => [runtimeType, message];

  @override
  String toString() => '$runtimeType: $message';
}

final class AuthenticationError extends AppError {
  const AuthenticationError(super.message, {super.cause});
}

final class AuthorizationError extends AppError {
  const AuthorizationError(super.message, {super.cause});
}

final class ValidationError extends AppError {
  const ValidationError(super.message, {this.fieldErrors, super.cause});

  /// Field name -> error message, for form-level display.
  final Map<String, String>? fieldErrors;

  @override
  List<Object?> get props => [...super.props, fieldErrors];
}

final class NetworkError extends AppError {
  const NetworkError(super.message, {super.cause});
}

final class PaymentError extends AppError {
  const PaymentError(super.message, {super.cause});
}

final class ShippingError extends AppError {
  const ShippingError(super.message, {super.cause});
}

final class StorageError extends AppError {
  const StorageError(super.message, {super.cause});
}

final class ProviderError extends AppError {
  const ProviderError(super.message, {super.cause});
}

final class NotFoundError extends AppError {
  const NotFoundError(super.message, {super.cause});
}

final class ConflictError extends AppError {
  const ConflictError(super.message, {super.cause});
}

final class RateLimitError extends AppError {
  const RateLimitError(super.message, {super.cause});
}

/// Fallback for errors that do not map to a known category.
final class UnknownError extends AppError {
  const UnknownError(super.message, {super.cause});
}
