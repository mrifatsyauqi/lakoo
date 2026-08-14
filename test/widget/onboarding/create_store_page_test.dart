import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lakoo/features/onboarding/presentation/create_store_page.dart';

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

    expect(find.text('Fashion Wanita'), findsOneWidget);
  });
}
