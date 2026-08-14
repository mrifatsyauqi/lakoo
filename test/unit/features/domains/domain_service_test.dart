import 'package:flutter_test/flutter_test.dart';
import 'package:laqoo/core/error/app_error.dart';
import 'package:laqoo/core/error/result.dart';
import 'package:laqoo/features/domains/application/domain_service.dart';
import 'package:laqoo/features/domains/domain/domain_repository.dart';
import 'package:laqoo/features/store/domain/entities/store_context.dart';
import 'package:mocktail/mocktail.dart';

class _MockDomainRepository extends Mock implements DomainRepository {}

void main() {
  late _MockDomainRepository repository;
  late DomainService service;

  setUp(() {
    repository = _MockDomainRepository();
    service = DomainService(repository);
  });

  group('DomainService.checkSubdomainAvailability', () {
    test('should pass the subdomain and platform domain through unchanged',
        () async {
      when(() => repository.checkSubdomainAvailability(
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
          )).thenAnswer((_) async => const Result.success(true));

      final result = await service.checkSubdomainAvailability(
        subdomain: 'budi-fashion',
        platformDomain: 'laaqo.com',
      );

      expect(result, const Result<bool>.success(true));
      verify(() => repository.checkSubdomainAvailability(
            subdomain: 'budi-fashion',
            platformDomain: 'laaqo.com',
          )).called(1);
    });

    test('should surface a taken subdomain as false, not an error', () async {
      when(() => repository.checkSubdomainAvailability(
            subdomain: any(named: 'subdomain'),
            platformDomain: any(named: 'platformDomain'),
          )).thenAnswer((_) async => const Result.success(false));

      final result = await service.checkSubdomainAvailability(
        subdomain: 'taken',
        platformDomain: 'laaqo.com',
      );

      expect(result.valueOrNull, isFalse);
    });
  });

  group('DomainService.resolveStoreByHost', () {
    test('should return the resolved StoreContext', () async {
      const context = StoreContext(
        storeId: 'store-1',
        storeName: 'Budi Fashion',
        domain: 'budi-fashion.laaqo.com',
        subscriptionStatus: 'active',
      );
      when(() => repository.resolveStoreByHost(any()))
          .thenAnswer((_) async => const Result.success(context));

      final result = await service.resolveStoreByHost('budi-fashion.laaqo.com');

      expect(result, const Result<StoreContext>.success(context));
    });

    test('should propagate a NotFoundError for an unresolvable host', () async {
      when(() => repository.resolveStoreByHost(any())).thenAnswer((_) async =>
          const Result.failure(NotFoundError('Toko tidak ditemukan.')));

      final result = await service.resolveStoreByHost('unknown.laaqo.com');

      expect(result.errorOrNull, isA<NotFoundError>());
    });
  });
}
