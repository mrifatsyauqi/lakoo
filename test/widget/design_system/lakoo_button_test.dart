import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lakoo/core/design_system/widgets/lakoo_button.dart';

void main() {
  group('LakooButton', () {
    testWidgets('should render its label and meet the 44px touch target',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LakooButton(label: 'Masuk', onPressed: () {}),
          ),
        ),
      );

      expect(find.text('Masuk'), findsOneWidget);
      final size = tester.getSize(find.byType(LakooButton));
      expect(size.height, greaterThanOrEqualTo(44));
    });

    testWidgets('should invoke onPressed when tapped', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LakooButton(label: 'Masuk', onPressed: () => tapped = true),
          ),
        ),
      );

      await tester.tap(find.byType(LakooButton));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('should show a spinner and ignore taps while loading',
        (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LakooButton(
                label: 'Masuk',
                isLoading: true,
                onPressed: () => tapped = true),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Masuk'), findsNothing);

      await tester.tap(find.byType(LakooButton));
      await tester.pump();

      expect(tapped, isFalse);
    });
  });
}
