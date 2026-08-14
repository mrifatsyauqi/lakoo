import 'package:flutter_test/flutter_test.dart';
import 'package:laqoo/core/error/app_error.dart';
import 'package:laqoo/core/utils/view_state.dart';

void main() {
  group('ViewState.when', () {
    // A missing branch is rejected by the compiler (all `when` parameters
    // are required) -- these tests verify the correct branch fires for each
    // state.

    test('should invoke initial for ViewState.initial', () {
      const state = ViewState<int>.initial();

      final result = state.when(
        initial: () => 'initial',
        loading: () => 'loading',
        success: (_) => 'success',
        empty: () => 'empty',
        error: (_) => 'error',
      );

      expect(result, 'initial');
    });

    test('should invoke loading for ViewState.loading', () {
      const state = ViewState<int>.loading();

      final result = state.when(
        initial: () => 'initial',
        loading: () => 'loading',
        success: (_) => 'success',
        empty: () => 'empty',
        error: (_) => 'error',
      );

      expect(result, 'loading');
    });

    test('should pass data through for ViewState.success', () {
      const state = ViewState<int>.success(7);

      final result = state.when(
        initial: () => 0,
        loading: () => 0,
        success: (data) => data,
        empty: () => 0,
        error: (_) => 0,
      );

      expect(result, 7);
    });

    test('should invoke empty for ViewState.empty', () {
      const state = ViewState<int>.empty();

      final result = state.when(
        initial: () => 'initial',
        loading: () => 'loading',
        success: (_) => 'success',
        empty: () => 'empty',
        error: (_) => 'error',
      );

      expect(result, 'empty');
    });

    test('should pass the exact error through for ViewState.error', () {
      const error = RateLimitError('too many requests');
      const state = ViewState<int>.error(error);

      final captured = state.when(
        initial: () => null,
        loading: () => null,
        success: (_) => null,
        empty: () => null,
        error: (e) => e,
      );

      expect(captured, same(error));
    });
  });
}
