import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/core/theme/app_theme.dart';
import 'package:laundryin/core/widgets/active_order_card.dart';
import 'package:laundryin/core/widgets/status_chip.dart';
import 'package:laundryin/features/cashier/presentation/cashier_screen.dart';
import 'package:laundryin/features/courier/presentation/courier_screen.dart';
import 'package:laundryin/features/order/data/fake_order_repository.dart';
import 'package:laundryin/features/order/domain/order_model.dart';
import 'package:laundryin/features/order/presentation/home_screen.dart';
import 'package:laundryin/features/order/presentation/order_providers.dart';
import 'package:laundryin/features/order/presentation/service_detail_screen.dart';

void main() {
  group('Courier Weight & Pricing Confirmation Tests', () {
    testWidgets(
      'ServiceDetailScreen for Jemput Kurir displays Menunggu Timbangan Kurir instead of fixed price',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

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

        // Open order modal
        await tester.tap(find.text('Pesan Sekarang'));
        await tester.pumpAndSettle();

        // Verify that default method contains 'Jemput Kurir'
        expect(find.textContaining('Jemput Kurir'), findsWidgets);

        // Scroll down in modal to view cost breakdown
        await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, -350), warnIfMissed: false);
        await tester.pumpAndSettle();

        // Verify cost breakdown has "Ditimbang Kurir Saat Dijemput" and "Menunggu Timbangan Kurir"
        expect(find.text('Ditimbang Kurir Saat Dijemput'), findsOneWidget);
        expect(find.text('Menunggu Timbangan Kurir'), findsOneWidget);
        expect(
          find.textContaining('Pakaian akan ditimbang langsung oleh kurir saat penjemputan'),
          findsOneWidget,
        );

        // Submit order with COD
        final submitButton = find.text('Konfirmasi Pesanan (COD)');
        await tester.ensureVisible(submitButton);
        await tester.pumpAndSettle();
        await tester.tap(submitButton);
        await tester.pumpAndSettle();

        // Verify active order created with isWeightConfirmedByCourier: false
        final activeOrder = await fakeRepo.getActiveOrder();
        expect(activeOrder?.orderMethod, 'Jemput Kurir');
        expect(activeOrder?.isWeightConfirmedByCourier, isFalse);
        expect(activeOrder?.courierConfirmedWeight, isNull);
        expect(activeOrder?.isAwaitingCourierWeight, isTrue);
      },
    );

    testWidgets(
      'HomeScreen tracking sheet displays scale notice when awaiting courier weight',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final unweighedOrder = OrderModel(
          orderId: 'ORD-TEST-001',
          serviceId: 'kiloan',
          serviceName: 'Cuci Kiloan (Menunggu Timbangan Kurir)',
          status: OrderStatus.kurirMenujuLokasi,
          scheduleText: 'Estimasi jemput: Hari ini',
          estimatedPrice: 0,
          tipCourier: 5000,
          paymentMethod: 'Tunai (COD)',
          paymentStatus: 'Belum Lunas',
          orderMethod: 'Jemput Kurir',
          isWeightConfirmedByCourier: false,
          courierConfirmedWeight: null,
          createdAt: DateTime.now(),
        );

        final fakeRepo = FakeOrderRepository();
        await fakeRepo.createOrder(unweighedOrder);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              orderRepositoryProvider.overrideWithValue(fakeRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        // Open tracking sheet by tapping directly on ActiveOrderCard
        final activeCard = find.byType(ActiveOrderCard);
        expect(activeCard, findsOneWidget);
        await tester.tap(activeCard);
        await tester.pumpAndSettle();

        // Verify tracking sheet shows "Menunggu Timbangan Kurir"
        expect(find.text('Menunggu Timbangan Kurir'), findsWidgets);
        expect(
          find.textContaining('Pakaian akan ditimbang kurir saat penjemputan'),
          findsOneWidget,
        );
        expect(find.text('Bayar Setelah Ditimbang Kurir'), findsOneWidget);
      },
    );

    testWidgets(
      'CourierScreen allows courier to select weight, ACC it, and updates total amount',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final fakeRepo = FakeOrderRepository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              orderRepositoryProvider.overrideWithValue(fakeRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const CourierScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Verify unweighed notice on task card
        expect(
          find.text('Bobot Belum Ditimbang: Menunggu Kurir ACC Berat'),
          findsOneWidget,
        );
        expect(
          find.text('⚖️ Timbang & ACC Berat Cucian'),
          findsOneWidget,
        );

        // Tap '⚖️ Timbang & ACC Berat Cucian'
        await tester.tap(find.text('⚖️ Timbang & ACC Berat Cucian'));
        await tester.pumpAndSettle();

        // Verify weight modal appears
        expect(find.text('Timbang & ACC Berat Cucian'), findsOneWidget);
        expect(find.text('Pilihan Cepat Berat Cucian (kg):'), findsOneWidget);
        expect(find.text('5 kg'), findsOneWidget);

        // Select '5 kg' chip
        await tester.tap(find.text('5 kg'));
        await tester.pumpAndSettle();

        // Scroll to ACC button inside modal SingleChildScrollView
        await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -350));
        await tester.pumpAndSettle();

        final accButton = find.text('ACC & Konfirmasi Berat Cucian');
        expect(accButton, findsOneWidget);

        // Tap 'ACC & Konfirmasi Berat Cucian'
        await tester.tap(accButton);
        await tester.pumpAndSettle();

        // Verify success snackbar
        expect(
          find.textContaining('berhasil di-ACC!'),
          findsOneWidget,
        );

        // Verify task card updated with confirmed weight
        expect(
          find.textContaining('Berat Di-ACC Kurir: 5'),
          findsOneWidget,
        );
        expect(
          find.textContaining('⚖️ Ubah Timbangan (5'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'CashierScreen displays Menunggu Timbangan Kurir for unweighed pickup orders',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const CashierScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Drag down to reveal order ORD-202610-002
        await tester.drag(find.byType(ListView).first, const Offset(0, -250));
        await tester.pumpAndSettle();

        // Verify cashier queue displays Menunggu Timbangan Kurir for unweighed order ORD-202610-002
        expect(find.text('Menunggu Timbangan Kurir'), findsOneWidget);
      },
    );
  });
}
