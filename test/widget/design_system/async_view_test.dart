import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laaqo/core/design_system/widgets/async_view.dart';
import 'package:laaqo/core/error/app_error.dart';
import 'package:laaqo/core/utils/view_state.dart';

void main() {
  group('AsyncView', () {
    Widget host(ViewState<String> state) {
      return MaterialApp(
        home: Scaffold(
          body: AsyncView<String>(
            state: state,
            builder: (context, data) => Text('data:$data'),
          ),
        ),
      );
    }

    testWidgets('should show a spinner while loading', (tester) async {
      await tester.pumpWidget(host(const ViewState.loading()));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('should render the builder with success data', (tester) async {
      await tester.pumpWidget(host(const ViewState.success('hello')));
      expect(find.text('data:hello'), findsOneWidget);
    });

    testWidgets('should show the empty message on empty state', (tester) async {
      await tester.pumpWidget(host(const ViewState.empty()));
      expect(find.text('Belum ada data.'), findsOneWidget);
    });

    testWidgets(
        'should show the error message and a retry button when onRetry is set',
        (tester) async {
      var retried = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AsyncView<String>(
              state: const ViewState.error(NetworkError('Tidak ada koneksi.')),
              builder: (context, data) => Text('data:$data'),
              onRetry: () => retried = true,
            ),
          ),
        ),
      );

      expect(find.text('Tidak ada koneksi.'), findsOneWidget);
      await tester.tap(find.text('Coba lagi'));
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('should render nothing for the initial state', (tester) async {
      await tester.pumpWidget(host(const ViewState.initial()));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.textContaining('data:'), findsNothing);
    });
  });
}
