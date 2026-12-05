import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/core/theme/app_theme.dart';
import 'package:laundryin/features/cashier/presentation/cashier_screen.dart';
import 'package:laundryin/features/courier/presentation/courier_screen.dart';
import 'package:laundryin/features/order/data/fake_order_repository.dart';
import 'package:laundryin/features/order/presentation/order_providers.dart';
import 'package:laundryin/features/order/presentation/service_detail_screen.dart';

void main() {
  group('ServiceDetailScreen Order Sheet Payment & Promo Tests', () {
    testWidgets(
      'allows selecting QRIS payment method and applying promo code',
      (tester) async {
        final fakeRepo = FakeOrderRepository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [orderRepositoryProvider.overrideWithValue(fakeRepo)],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const ServiceDetailScreen(serviceId: 'kiloan'),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        // Open order sheet
        await tester.tap(find.text('Pesan Sekarang'));
        await tester.pumpAndSettle();

        expect(find.text('Konfirmasi Pesanan'), findsOneWidget);

        // Verify promo chips are available (BARU30)
        final promoChip = find.text('BARU30 (Diskon 30%)');
        await tester.ensureVisible(promoChip);
        await tester.pumpAndSettle();
        expect(promoChip, findsOneWidget);

        // Tap on BARU30 promo chip
        await tester.tap(promoChip);
        await tester.pumpAndSettle();

        // Verify promo is applied and displays discount
        expect(find.textContaining('Diskon Pengguna Baru 30%'), findsOneWidget);

        // Select QRIS as payment method
        final qrisOption = find.text('QRIS Instan');
        await tester.ensureVisible(qrisOption);
        await tester.pumpAndSettle();
        await tester.tap(qrisOption);
        await tester.pumpAndSettle();

        final payButton = find.text('Lanjut Pembayaran (QRIS)');
        await tester.ensureVisible(payButton);
        await tester.pumpAndSettle();
        expect(payButton, findsOneWidget);

        // Tap 'Lanjut Pembayaran (QRIS)'
        await tester.tap(payButton);
        await tester.pumpAndSettle();

        // Verify simulated QRIS dialog appears
        expect(find.text('Pembayaran QRIS'), findsOneWidget);
        expect(find.text('QRIS EXPRES LAUNDRY'), findsOneWidget);
        expect(find.text('Saya Sudah Bayar (Lunas)'), findsOneWidget);

        // Confirm payment
        await tester.tap(find.text('Saya Sudah Bayar (Lunas)'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        // Verify active order in repository was updated
        final activeOrder = await fakeRepo.getActiveOrder();
        expect(activeOrder?.paymentMethod, 'QRIS');
        expect(activeOrder?.paymentStatus, 'Lunas');
        expect(activeOrder?.promoCode, 'BARU30');
      },
    );

    testWidgets('allows customer to change pickup address and provide courier notes', (tester) async {
      final fakeRepo = FakeOrderRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            orderRepositoryProvider.overrideWithValue(fakeRepo),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ServiceDetailScreen(serviceId: 'kiloan'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Open order sheet
      await tester.tap(find.text('Pesan Sekarang'));
      await tester.pumpAndSettle();

      // Verify default pickup location is shown
      expect(find.text('Lokasi Jemput Pakaian'), findsOneWidget);
      expect(find.text('Jl. Merpati No. 12, Sukajadi'), findsOneWidget);

      // Tap 'Ganti Alamat'
      final changeAddressBtn = find.text('Ganti Alamat');
      await tester.ensureVisible(changeAddressBtn);
      await tester.pumpAndSettle();
      await tester.tap(changeAddressBtn);
      await tester.pumpAndSettle();

      // Verify address selection sheet is displayed
      expect(find.text('Pilih Alamat Jemput Kurir'), findsOneWidget);
      expect(find.text('Gedung Graha Lt. 3, Sudirman'), findsOneWidget);

      // Select 'Kantor' address
      await tester.tap(find.text('Gedung Graha Lt. 3, Sudirman'));
      await tester.pumpAndSettle();

      // Verify selected address is updated in order sheet
      expect(find.text('Gedung Graha Lt. 3, Sudirman'), findsOneWidget);

      // Enter notes for courier
      final notesField = find.byWidgetPredicate(
        (w) => w is TextField && (w.decoration?.hintText?.contains('Catatan patokan') ?? false),
      );
      await tester.ensureVisible(notesField);
      await tester.pumpAndSettle();
      await tester.enterText(notesField, 'Lobby Barat, titip resepsionis');
      await tester.pumpAndSettle();

      // Submit order (COD)
      final submitButton = find.text('Konfirmasi Pesanan (COD)');
      await tester.ensureVisible(submitButton);
      await tester.pumpAndSettle();
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Verify order saved with custom address and notes
      final activeOrder = await fakeRepo.getActiveOrder();
      expect(activeOrder?.pickupAddress, 'Gedung Graha Lt. 3, Sudirman');
      expect(activeOrder?.pickupNotes, 'Lobby Barat, titip resepsionis');
      expect(activeOrder?.orderMethod, 'Jemput Kurir');
    });
  });

  group('CashierScreen Non-Cash Payment Receipt Test', () {
    testWidgets('allows cashier to record non-cash QRIS payment', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const CashierScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap 'Bayar Tunai' on unpaid order
      final payButton = find.text('Bayar Tunai').first;
      await tester.tap(payButton);
      await tester.pumpAndSettle();

      expect(find.text('Catat Pembayaran Tunai'), findsOneWidget);
      expect(find.text('📱 QRIS'), findsOneWidget);

      // Select QRIS payment chip
      await tester.tap(find.text('📱 QRIS'));
      await tester.pumpAndSettle();

      expect(find.text('Terima QRIS'), findsOneWidget);

      // Record QRIS payment
      await tester.tap(find.text('Terima QRIS'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Pembayaran QRIS'), findsOneWidget);
      expect(find.textContaining('berhasil dicatat!'), findsOneWidget);
    });
  });

  group('CourierScreen Payment Status & Collection Test', () {
    testWidgets(
      'displays payment status badges on task cards and prompts COD in task completion',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const CourierScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Check payment status badges
        // TSK-001 has Tagih Tunai, TSK-002 has Lunas
        expect(find.textContaining('Tagih Tunai:'), findsOneWidget);

        await tester.drag(find.byType(ListView).first, const Offset(0, -250));
        await tester.pumpAndSettle();

        expect(find.textContaining('Lunas (QRIS)'), findsOneWidget);

        // Open task 1 (Unpaid COD)
        final updateButton = find.text('Update').first;
        await tester.ensureVisible(updateButton);
        await tester.pumpAndSettle();
        await tester.tap(updateButton);
        await tester.pumpAndSettle();

        // Verify COD warning appears in modal
        expect(find.textContaining('Tagihan Tunai (COD):'), findsOneWidget);
        final finishBtn = find.text('Selesaikan Tugas');
        expect(finishBtn, findsOneWidget);
        await tester.ensureVisible(finishBtn);
        await tester.pumpAndSettle();

        await tester.tap(finishBtn);
        await tester.pumpAndSettle();

        expect(find.textContaining('berhasil diselesaikan!'), findsOneWidget);
      },
    );
  });
}

