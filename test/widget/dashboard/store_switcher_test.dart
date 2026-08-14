import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laqoo/core/error/result.dart';
import 'package:laqoo/features/dashboard/presentation/store_switcher.dart';
import 'package:laqoo/features/store/application/store_providers.dart';
import 'package:laqoo/features/store/domain/entities/store.dart';
import 'package:laqoo/features/store/domain/store_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockStoreRepository extends Mock implements StoreRepository {}

const _store = Store(
  id: 's-1',
  tenantId: 't-1',
  name: 'Budi Fashion',
  slug: 'budi-fashion',
  currency: 'IDR',
  timezone: 'Asia/Jakarta',
  status: StoreStatus.active,
);

void main() {
  testWidgets('should show the current store name with an expand affordance',
      (tester) async {
    final storeRepository = _MockStoreRepository();
    when(storeRepository.currentStore)
        .thenAnswer((_) async => const Result.success(_store));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeRepositoryProvider.overrideWithValue(storeRepository),
        ],
        child: MaterialApp(
          home: Scaffold(appBar: AppBar(title: const StoreSwitcher())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Budi Fashion'), findsOneWidget);
    expect(find.byIcon(Icons.expand_more), findsOneWidget);
  });

  testWidgets('tapping should show a multi-store coming-later notice',
      (tester) async {
    final storeRepository = _MockStoreRepository();
    when(storeRepository.currentStore)
        .thenAnswer((_) async => const Result.success(_store));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeRepositoryProvider.overrideWithValue(storeRepository),
        ],
        child: MaterialApp(
          home: Scaffold(appBar: AppBar(title: const StoreSwitcher())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(InkWell));
    await tester.pump();

    expect(find.text('Multi-toko hadir di fase berikutnya.'), findsOneWidget);
  });
}
