import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lakoo/core/error/app_error.dart';
import 'package:lakoo/core/error/result.dart';
import 'package:lakoo/core/utils/view_state.dart';
import 'package:lakoo/features/auth/application/auth_providers.dart';
import 'package:lakoo/features/auth/application/login_controller.dart';
import 'package:lakoo/features/auth/domain/auth_repository.dart';
import 'package:lakoo/features/auth/domain/auth_user.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository authRepository;
  late ProviderContainer container;

  setUp(() {
    authRepository = _MockAuthRepository();
    container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(authRepository)],
    );
    addTearDown(container.dispose);
  });

  group('LoginController', () {
    test('should be ViewState.initial before any submission', () {
      expect(container.read(loginControllerProvider),
          const ViewState<AuthUser>.initial());
    });

    test('should transition loading -> success on a successful sign-in',
        () async {
      const user = AuthUser(id: 'user-1', email: 'budi@example.com');
      when(() => authRepository.signInWithEmail(
              email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => const Result.success(user));

      final future = container
          .read(loginControllerProvider.notifier)
          .submit(email: 'budi@example.com', password: 'secret123');

      expect(container.read(loginControllerProvider),
          const ViewState<AuthUser>.loading());

      await future;

      expect(container.read(loginControllerProvider),
          const ViewState<AuthUser>.success(user));
    });

    test(
        'should transition loading -> error with the repository AppError on failure',
        () async {
      const error = AuthenticationError('Email atau kata sandi salah.');
      when(() => authRepository.signInWithEmail(
              email: any(named: 'email'), password: any(named: 'password')))
          .thenAnswer((_) async => const Result.failure(error));

      await container
          .read(loginControllerProvider.notifier)
          .submit(email: 'budi@example.com', password: 'wrong');

      final state = container.read(loginControllerProvider);
      expect(state, isA<ViewError<AuthUser>>());
      expect((state as ViewError<AuthUser>).error, same(error));
    });
  });
}
