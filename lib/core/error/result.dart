import 'package:equatable/equatable.dart';

import 'app_error.dart';

/// Explicit success/failure contract for repository and use-case calls.
///
/// Repositories return `Result<T>` instead of throwing, so callers (Riverpod
/// controllers) are forced to handle the error path -- see
/// ARCHITECTURE_LAKOO_v2.0.md SS44 and DEVELOPMENT_RULES_LAKOO_v2.0.md SS29.
sealed class Result<T> extends Equatable {
  const Result();

  const factory Result.success(T value) = Success<T>;

  const factory Result.failure(AppError error) = Failure<T>;

  bool get isSuccess => this is Success<T>;

  bool get isFailure => this is Failure<T>;

  /// Returns the success value, or `null` if this is a [Failure].
  T? get valueOrNull => switch (this) {
        Success<T>(:final value) => value,
        Failure<T>() => null,
      };

  /// Returns the error, or `null` if this is a [Success].
  AppError? get errorOrNull => switch (this) {
        Success<T>() => null,
        Failure<T>(:final error) => error,
      };

  /// Folds this result into a single value, handling both branches.
  R fold<R>(
      R Function(T value) onSuccess, R Function(AppError error) onFailure) {
    return switch (this) {
      Success<T>(:final value) => onSuccess(value),
      Failure<T>(:final error) => onFailure(error),
    };
  }

  /// Transforms the success value, leaving a [Failure] untouched.
  Result<R> map<R>(R Function(T value) transform) {
    return switch (this) {
      Success<T>(:final value) => Result.success(transform(value)),
      Failure<T>(:final error) => Result.failure(error),
    };
  }
}

final class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;

  @override
  List<Object?> get props => [value];
}

final class Failure<T> extends Result<T> {
  const Failure(this.error);

  final AppError error;

  @override
  List<Object?> get props => [error];
}
