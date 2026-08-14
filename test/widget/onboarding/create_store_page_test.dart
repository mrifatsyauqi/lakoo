import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laaqo/features/onboarding/presentation/create_store_page.dart';

import '../../helpers/viewport.dart';

void main() {
  testWidgets(
      'CreateStorePage should show a validation error for an empty store name',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CreateStorePage()),
      ),
    );

    await tester.tap(find.text('Lanjutkan'));
    await tester.pump();

    expect(find.text('Nama toko wajib diisi.'), findsOneWidget);
  });

  testWidgets(
      'CreateStorePage should show the category dropdown with a default value',
      (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CreateStorePage()),
      ),
    );

    expect(find.text('Fashion'), findsOneWidget);
  });

  testWidgets('CreateStorePage should show the mobile progress dots',
      (tester) async {
    setTestViewportSize(tester, mobileViewport);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CreateStorePage()),
      ),
    );

    expect(
      tester
          .widgetList<Semantics>(find.byType(Semantics))
          .any((s) => s.properties.label == 'Langkah 2 dari 4'),
      isTrue,
    );
  });

  testWidgets('CreateStorePage should show a desktop two-column layout',
      (tester) async {
    setTestViewportSize(tester, desktopViewport);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: CreateStorePage()),
      ),
    );

    expect(find.text('LAAQO'), findsOneWidget);
    expect(find.text('Toko'), findsOneWidget);
  });
}
