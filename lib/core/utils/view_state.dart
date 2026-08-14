import 'package:equatable/equatable.dart';

import '../error/app_error.dart';

/// Typed screen state for asynchronous data-driven screens.
///
/// Every async screen must represent these states explicitly instead of
/// ad hoc booleans (`isLoading`, `isError`, ...) -- see
/// DEVELOPMENT_RULES_LAAQO_v2.0.md SS10 and ARCHITECTURE_LAAQO_v2.0.md SS34.
sealed class ViewState<T> extends Equatable {
  const ViewState();

  const factory ViewState.initial() = ViewInitial<T>;

  const factory ViewState.loading() = ViewLoading<T>;

  const factory ViewState.success(T data) = ViewSuccess<T>;

  const factory ViewState.empty() = ViewEmpty<T>;

  const factory ViewState.error(AppError error) = ViewError<T>;

  R when<R>({
    required R Function() initial,
    required R Function() loading,
    required R Function(T data) success,
    required R Function() empty,
    required R Function(AppError error) error,
  }) {
    return switch (this) {
      ViewInitial<T>() => initial(),
      ViewLoading<T>() => loading(),
      ViewSuccess<T>(:final data) => success(data),
      ViewEmpty<T>() => empty(),
      ViewError<T>(error: final err) => error(err),
    };
  }
}

final class ViewInitial<T> extends ViewState<T> {
  const ViewInitial();

  @override
  List<Object?> get props => [];
}

final class ViewLoading<T> extends ViewState<T> {
  const ViewLoading();

  @override
  List<Object?> get props => [];
}

final class ViewSuccess<T> extends ViewState<T> {
  const ViewSuccess(this.data);

  final T data;

  @override
  List<Object?> get props => [data];
}

final class ViewEmpty<T> extends ViewState<T> {
  const ViewEmpty();

  @override
  List<Object?> get props => [];
}

final class ViewError<T> extends ViewState<T> {
  const ViewError(this.error);

  final AppError error;

  @override
  List<Object?> get props => [error];
}
