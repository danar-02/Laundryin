import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/core/theme/app_theme.dart';
import 'package:laundryin/core/widgets/courier_tip_selector.dart';

void main() {
  Widget buildTestWidget({
    required int selectedTip,
    required ValueChanged<int> onTipChanged,
  }) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: CourierTipSelector(
            selectedTip: selectedTip,
            onTipChanged: onTipChanged,
          ),
        ),
      ),
    );
  }

  group('CourierTipSelector widget tests', () {
    testWidgets('renders all preset options and header correctly', (tester) async {
      int currentTip = 0;

      await tester.pumpWidget(
        buildTestWidget(
          selectedTip: currentTip,
          onTipChanged: (val) => currentTip = val,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tip untuk Kurir'), findsOneWidget);
      expect(find.text('Tanpa Tip'), findsOneWidget);
      expect(find.text('Rp2.000'), findsOneWidget);
      expect(find.text('Rp5.000'), findsOneWidget);
      expect(find.text('Rp10.000'), findsOneWidget);
      expect(find.text('Rp20.000'), findsOneWidget);
      expect(find.text('Lainnya'), findsOneWidget);
    });

    testWidgets('tapping a preset updates tip amount', (tester) async {
      int currentTip = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return buildTestWidget(
              selectedTip: currentTip,
              onTipChanged: (val) {
                setState(() => currentTip = val);
              },
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // Tap Rp5.000
      await tester.tap(find.text('Rp5.000'));
      await tester.pumpAndSettle();

      expect(currentTip, 5000);
      expect(find.textContaining('Terima kasih atas apresiasimu!'), findsOneWidget);

      // Tap Rp10.000
      await tester.tap(find.text('Rp10.000'));
      await tester.pumpAndSettle();

      expect(currentTip, 10000);
    });

    testWidgets('tapping Lainnya shows custom textfield and allows typing', (tester) async {
      int currentTip = 0;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return buildTestWidget(
              selectedTip: currentTip,
              onTipChanged: (val) {
                setState(() => currentTip = val);
              },
            );
          },
        ),
      );
      await tester.pumpAndSettle();

      // Tap 'Lainnya'
      await tester.tap(find.text('Lainnya'));
      await tester.pumpAndSettle();

      // Textfield should now appear
      final textFieldFinder = find.byType(TextField);
      expect(textFieldFinder, findsOneWidget);

      // Enter custom tip '15000'
      await tester.enterText(textFieldFinder, '15000');
      await tester.pumpAndSettle();

      expect(currentTip, 15000);
    });
  });
}
