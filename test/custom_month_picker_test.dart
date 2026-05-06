import 'package:custom_month_picker/custom_month_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CustomMonthPicker widget', () {
    testWidgets('renders title and all 12 default months', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomMonthPicker(onMonthSelected: (_) {}),
          ),
        ),
      );

      expect(find.text('Select a Month'), findsOneWidget);
      for (final m in kDefaultMonthLabels) {
        expect(find.text(m), findsOneWidget);
      }
    });

    testWidgets('respects custom title and labels', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomMonthPicker(
              title: 'Pick a month',
              months: const ['Q1', 'Q2', 'Q3', 'Q4'],
              crossAxisCount: 2,
              onMonthSelected: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Pick a month'), findsOneWidget);
      expect(find.text('Q1'), findsOneWidget);
      expect(find.text('Q4'), findsOneWidget);
      expect(find.text('Jan'), findsNothing);
    });

    testWidgets('tapping an enabled tile fires onMonthSelected',
        (tester) async {
      String? picked;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomMonthPicker(
              onMonthSelected: (m) => picked = m,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mar'));
      await tester.pump();
      expect(picked, 'Mar');
    });

    testWidgets('tapping a disabled tile does NOT fire onMonthSelected',
        (tester) async {
      String? picked;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomMonthPicker(
              enabledUpToIndex: 3,
              onMonthSelected: (m) => picked = m,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Mar'));
      await tester.pump();
      expect(picked, 'Mar');

      picked = null;
      await tester.tap(find.text('Dec'));
      await tester.pump();
      expect(picked, isNull);
    });
  });

  group('CustomMonthPicker.show', () {
    testWidgets('returns the selected month', (tester) async {
      String? result;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    result = await CustomMonthPicker.show(context);
                  },
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Select a Month'), findsOneWidget);

      await tester.tap(find.text('Jul'));
      await tester.pumpAndSettle();

      expect(result, 'Jul');
      expect(find.text('Select a Month'), findsNothing);
    });
  });
}
