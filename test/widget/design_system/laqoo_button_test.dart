import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laqoo/core/design_system/widgets/laqoo_button.dart';

void main() {
  group('LaqooButton', () {
    testWidgets('should render its label and meet the 44px touch target',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LaqooButton(label: 'Masuk', onPressed: () {}),
          ),
        ),
      );

      expect(find.text('Masuk'), findsOneWidget);
      final size = tester.getSize(find.byType(LaqooButton));
      expect(size.height, greaterThanOrEqualTo(44));
    });

    testWidgets('should invoke onPressed when tapped', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LaqooButton(label: 'Masuk', onPressed: () => tapped = true),
          ),
        ),
      );

      await tester.tap(find.byType(LaqooButton));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('should show a spinner and ignore taps while loading',
        (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LaqooButton(
                label: 'Masuk',
                isLoading: true,
                onPressed: () => tapped = true),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Masuk'), findsNothing);

      await tester.tap(find.byType(LaqooButton));
      await tester.pump();

      expect(tapped, isFalse);
    });
  });
}
