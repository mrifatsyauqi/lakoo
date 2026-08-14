import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lakoo/core/error/result.dart';
import 'package:lakoo/features/dashboard/presentation/dashboard_overview_page.dart';
import 'package:lakoo/features/store/application/store_providers.dart';
import 'package:lakoo/features/store/domain/entities/store.dart';
import 'package:lakoo/features/store/domain/store_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/viewport.dart';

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
  late _MockStoreRepository storeRepository;

  setUp(() {
    storeRepository = _MockStoreRepository();
    when(() => storeRepository.currentStore())
        .thenAnswer((_) async => const Result.success(_store));
  });

  Widget buildApp() {
    return ProviderScope(
      overrides: [
        storeRepositoryProvider.overrideWithValue(storeRepository),
      ],
      child: const MaterialApp(home: DashboardOverviewPage()),
    );
  }

  testWidgets(
      'should show the welcome message, store name, and setup checklist',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.textContaining('Selamat datang di Lakoo'), findsOneWidget);
    expect(find.text('Budi Fashion'), findsOneWidget);
    expect(find.text('Toko dibuat'), findsOneWidget);
    expect(find.text('Tambah produk pertama'), findsOneWidget);
  });

  testWidgets('Customize Store CTA should show a coming-later notice',
      (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Kustomisasi Toko'));
    await tester.pump();

    expect(find.text('Kustomisasi tema lengkap hadir di fase berikutnya.'),
        findsOneWidget);
  });

  testWidgets('should not overflow on mobile, tablet, or desktop viewports',
      (tester) async {
    for (final size in [mobileViewport, tabletViewport, desktopViewport]) {
      setTestViewportSize(tester, size);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    }
  });
}
