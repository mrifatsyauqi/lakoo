import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laaqo/core/design_system/widgets/laaqo_button.dart';

void main() {
  group('LaaqoButton', () {
    testWidgets('should render its label and meet the 44px touch target',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LaaqoButton(label: 'Masuk', onPressed: () {}),
          ),
        ),
      );

      expect(find.text('Masuk'), findsOneWidget);
      final size = tester.getSize(find.byType(LaaqoButton));
      expect(size.height, greaterThanOrEqualTo(44));
    });

    testWidgets('should invoke onPressed when tapped', (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LaaqoButton(label: 'Masuk', onPressed: () => tapped = true),
          ),
        ),
      );

      await tester.tap(find.byType(LaaqoButton));
      await tester.pump();

      expect(tapped, isTrue);
    });

    testWidgets('should show a spinner and ignore taps while loading',
        (tester) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LaaqoButton(
                label: 'Masuk',
                isLoading: true,
                onPressed: () => tapped = true),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Masuk'), findsNothing);

      await tester.tap(find.byType(LaaqoButton));
      await tester.pump();

      expect(tapped, isFalse);
    });
  });
}
