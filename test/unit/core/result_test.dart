import 'package:flutter_test/flutter_test.dart';
import 'package:laqoo/core/error/app_error.dart';
import 'package:laqoo/core/error/result.dart';

void main() {
  group('Result', () {
    test('success should carry the value and report isSuccess', () {
      const result = Result<int>.success(42);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect(result.valueOrNull, 42);
      expect(result.errorOrNull, isNull);
    });

    test('failure should carry the error and report isFailure', () {
      const error = NetworkError('offline');
      const result = Result<int>.failure(error);

      expect(result.isFailure, isTrue);
      expect(result.isSuccess, isFalse);
      expect(result.valueOrNull, isNull);
      expect(result.errorOrNull, error);
    });

    test('fold should invoke onSuccess for a Success', () {
      const result = Result<int>.success(10);

      final folded = result.fold(
          (value) => 'value:$value', (error) => 'error:${error.message}');

      expect(folded, 'value:10');
    });

    test('fold should invoke onFailure for a Failure', () {
      const result = Result<int>.failure(ValidationError('invalid'));

      final folded = result.fold(
          (value) => 'value:$value', (error) => 'error:${error.message}');

      expect(folded, 'error:invalid');
    });

    test('map should transform a Success value without touching a Failure', () {
      const success = Result<int>.success(2);
      const failure = Result<int>.failure(NotFoundError('missing'));

      expect(success.map((value) => value * 10).valueOrNull, 20);
      expect(
          failure.map((value) => value * 10).errorOrNull, isA<NotFoundError>());
    });
  });
}
