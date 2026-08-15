import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laaqo/core/error/app_error.dart';
import 'package:laaqo/core/error/result.dart';
import 'package:laaqo/core/utils/view_state.dart';
import 'package:laaqo/features/auth/application/auth_providers.dart';
import 'package:laaqo/features/auth/application/register_controller.dart';
import 'package:laaqo/features/auth/domain/auth_repository.dart';
import 'package:laaqo/features/auth/domain/auth_user.dart';
import 'package:laaqo/features/auth/domain/registration_outcome.dart';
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

  group('RegisterController', () {
    test('should be ViewState.initial before any submission', () {
      expect(container.read(registerControllerProvider),
          const ViewState<RegistrationOutcome>.initial());
    });

    test(
        'should transition loading -> success with emailConfirmationRequired '
        'true when signUp returns no session', () async {
      const outcome = RegistrationOutcome(
        user: AuthUser(id: 'user-1', email: 'budi@example.com'),
        emailConfirmationRequired: true,
      );
      when(() => authRepository.register(
            email: any(named: 'email'),
            password: any(named: 'password'),
            fullName: any(named: 'fullName'),
          )).thenAnswer((_) async => const Result.success(outcome));

      final future = container.read(registerControllerProvider.notifier).submit(
            email: 'budi@example.com',
            password: 'secret123',
            fullName: 'Budi',
          );

      expect(container.read(registerControllerProvider),
          const ViewState<RegistrationOutcome>.loading());

      await future;

      final state = container.read(registerControllerProvider);
      expect(state, isA<ViewSuccess<RegistrationOutcome>>());
      expect(
          (state as ViewSuccess<RegistrationOutcome>)
              .data
              .emailConfirmationRequired,
          isTrue);
    });

    test(
        'should transition loading -> success with emailConfirmationRequired '
        'false when signUp returns a real session', () async {
      const outcome = RegistrationOutcome(
        user: AuthUser(id: 'user-1', email: 'budi@example.com'),
        emailConfirmationRequired: false,
      );
      when(() => authRepository.register(
            email: any(named: 'email'),
            password: any(named: 'password'),
            fullName: any(named: 'fullName'),
          )).thenAnswer((_) async => const Result.success(outcome));

      await container.read(registerControllerProvider.notifier).submit(
            email: 'budi@example.com',
            password: 'secret123',
            fullName: 'Budi',
          );

      final state = container.read(registerControllerProvider);
      expect(state, isA<ViewSuccess<RegistrationOutcome>>());
      expect(
          (state as ViewSuccess<RegistrationOutcome>)
              .data
              .emailConfirmationRequired,
          isFalse);
    });

    test(
        'should transition loading -> error with the repository AppError on failure',
        () async {
      const error = ValidationError('Email sudah terdaftar.');
      when(() => authRepository.register(
            email: any(named: 'email'),
            password: any(named: 'password'),
            fullName: any(named: 'fullName'),
          )).thenAnswer((_) async => const Result.failure(error));

      await container.read(registerControllerProvider.notifier).submit(
            email: 'budi@example.com',
            password: 'secret123',
            fullName: 'Budi',
          );

      final state = container.read(registerControllerProvider);
      expect(state, isA<ViewError<RegistrationOutcome>>());
      expect((state as ViewError<RegistrationOutcome>).error, same(error));
    });
  });
}
