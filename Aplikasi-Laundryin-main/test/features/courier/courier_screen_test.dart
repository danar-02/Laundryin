import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/core/theme/app_theme.dart';
import 'package:laundryin/features/courier/presentation/courier_screen.dart';

void main() {
  Widget buildTestWidget() {
    return ProviderScope(
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const CourierScreen(),
      ),
    );
  }

  group('CourierScreen portal tests (K-01 to K-04)', () {
    testWidgets('renders courier header, tasks list, and tip badges', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Portal Kurir'), findsOneWidget);
      expect(find.text('Role: Kurir'), findsOneWidget);
      expect(find.textContaining('Total Tip: Rp15.000'), findsOneWidget);
      expect(find.text('TSK-001'), findsOneWidget);
      expect(find.text('Tip: Rp5.000'), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -250));
      await tester.pumpAndSettle();
      expect(find.text('TSK-002'), findsOneWidget);
      expect(find.text('Tip: Rp10.000'), findsOneWidget);
    });

    testWidgets('filters tasks by type Jemput and Antar', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap filter 'Jemput (1)'
      await tester.tap(find.text('Jemput (1)'));
      await tester.pumpAndSettle();

      expect(find.text('TSK-001'), findsOneWidget);
      expect(find.text('TSK-002'), findsNothing);

      // Tap filter 'Antar (1)'
      await tester.tap(find.text('Antar (1)'));
      await tester.pumpAndSettle();

      expect(find.text('TSK-001'), findsNothing);
      expect(find.text('TSK-002'), findsOneWidget);
    });

    testWidgets('opens task completion modal with tip callout and completes task', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap 'Update' on the first task
      final updateButton = find.text('Update').first;
      await tester.ensureVisible(updateButton);
      await tester.pumpAndSettle();
      await tester.tap(updateButton);
      await tester.pumpAndSettle();

      expect(find.text('Konfirmasi Bukti Tugas'), findsOneWidget);
      expect(find.textContaining('Apresiasi Pelanggan: Rp5.000'), findsOneWidget);
      expect(find.text('Selesaikan Tugas'), findsOneWidget);

      final finishBtn = find.text('Selesaikan Tugas');
      await tester.ensureVisible(finishBtn);
      await tester.pumpAndSettle();
      await tester.tap(finishBtn);
      await tester.pumpAndSettle();

      expect(find.textContaining('berhasil diselesaikan!'), findsOneWidget);
    });

    testWidgets('opens contact customer modal with WhatsApp and call options', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap 'Hubungi' on task
      final hubungiButton = find.text('Hubungi').first;
      await tester.tap(hubungiButton);
      await tester.pumpAndSettle();

      // Verify contact modal
      expect(find.text('Pilihan Kontak Pelanggan'), findsOneWidget);
      expect(find.text('WhatsApp Pelanggan'), findsOneWidget);
      expect(find.text('Panggilan Suara / Telepon'), findsOneWidget);
      expect(find.text('Chat WA'), findsOneWidget);
    });

    testWidgets('renders pickup address, notes, and Peta button on task card', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Jl. Anggrek No. 15, Sukajadi'), findsOneWidget);
      expect(find.textContaining('Pagar hitam, samping warung kelontong'), findsOneWidget);
      expect(find.text('Peta'), findsWidgets);
    });
  });
}
