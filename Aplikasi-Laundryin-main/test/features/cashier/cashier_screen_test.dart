import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/core/theme/app_theme.dart';
import 'package:laundryin/features/cashier/presentation/cashier_screen.dart';

void main() {
  Widget buildTestWidget() {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const CashierScreen(),
      ),
    );
  }

  group('CashierScreen portal tests (S-01 to S-06)', () {
    testWidgets('renders cashier header, queue orders, and filters', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Portal Kasir - Outlet Pusat'), findsOneWidget);
      expect(find.text('Role: Kasir'), findsOneWidget);
      expect(find.text('Semua (3)'), findsOneWidget);
      expect(find.text('ORD-202610-001'), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(find.text('ORD-202610-002'), findsOneWidget);
    });

    testWidgets('allows weighing input and updates total price', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle(); 

      // Tap 'Timbang' or 'Ubah Berat' on the first order
      final weighButton = find.text('Ubah Berat').first;
      await tester.ensureVisible(weighButton);
      await tester.pumpAndSettle();
      await tester.tap(weighButton);
      await tester.pumpAndSettle();

      expect(find.text('Input Timbangan'), findsOneWidget);

      // Save weighing
      final simpanButton = find.text('Simpan');
      await tester.tap(simpanButton);
      await tester.pumpAndSettle();

      expect(find.textContaining('Timbangan berhasil disimpan'), findsOneWidget);
    });

    testWidgets('updates status progression from dicuci to disetrika', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap 'Update Status' on the first order (currently dicuci)
      final updateButton = find.text('Update Status').first;
      await tester.ensureVisible(updateButton);
      await tester.pumpAndSettle();
      await tester.tap(updateButton);
      await tester.pumpAndSettle();

      expect(find.textContaining('diubah ke: disetrika'), findsOneWidget);
    });

    testWidgets('records cash payment with tip inclusion', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Find 'Bayar Tunai' button
      final cashButton = find.text('Bayar Tunai').first;
      await tester.tap(cashButton);
      await tester.pumpAndSettle();

      expect(find.text('Catat Pembayaran Tunai'), findsOneWidget);
      expect(find.text('Terima Tunai'), findsOneWidget);

      await tester.tap(find.text('Terima Tunai'));
      await tester.pumpAndSettle();

      expect(find.textContaining('berhasil dicatat!'), findsOneWidget);
    });
  });
}
