import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/core/theme/app_theme.dart';
import 'package:laundryin/core/widgets/status_chip.dart';
import 'package:laundryin/features/cashier/presentation/cashier_screen.dart';
import 'package:laundryin/features/courier/presentation/courier_screen.dart';
import 'package:laundryin/features/order/data/fake_order_repository.dart';
import 'package:laundryin/features/order/domain/order_model.dart';
import 'package:laundryin/features/order/presentation/home_screen.dart';
import 'package:laundryin/features/order/presentation/order_providers.dart';

void main() {
  group('Order History & Cross-Role Verification Tests', () {
    test(
      'FakeOrderRepository preserves previous orders in getOrderHistory when creating new orders',
      () async {
        final repo = FakeOrderRepository();
        final initialHistory = await repo.getOrderHistory();
        expect(initialHistory.length, 3);

        final newOrder = OrderModel(
          orderId: 'ORD-NEW-101',
          serviceId: 'kiloan',
          serviceName: 'Cuci Kiloan • Cuci + Rapikan (Tanpa Setrika)',
          status: OrderStatus.kurirMenujuLokasi,
          scheduleText: 'Estimasi jemput: Hari ini',
          estimatedPrice: 15000,
          customerName: 'Rina Marlina',
          customerPhone: '081233445566',
          pickupAddress: 'Jl. Melati No. 7, Dago',
          pickupNotes: 'Rumah cat putih',
          fragrance: 'Akasia & Sakura',
          treatmentOption: 'Cuci + Rapikan (Tanpa Setrika)',
          unitPrice: 5000,
          createdAt: DateTime.now(),
        );

        await repo.createOrder(newOrder);
        final updatedHistory = await repo.getOrderHistory();
        expect(updatedHistory.length, 4);
        expect(updatedHistory.first.orderId, 'ORD-NEW-101');
        expect(updatedHistory.first.customerName, 'Rina Marlina');

        await repo.confirmCourierWeight('ORD-NEW-101', 4.0);
        final weighedHistory = await repo.getOrderHistory();
        expect(weighedHistory.first.courierConfirmedWeight, 4.0);
        expect(weighedHistory.first.finalPrice, 20000);
      },
    );

    testWidgets(
      'Customer HomeScreen Pesanan tab shows active orders, full Riwayat Pesanan, and Cek Data sheet',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final repo = FakeOrderRepository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [orderRepositoryProvider.overrideWithValue(repo)],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        // Switch to Bottom Nav Tab 1: 'Pesanan'
        await tester.tap(find.text('Pesanan'));
        await tester.pumpAndSettle();

        expect(find.text('Pesanan Aktif (1)'), findsOneWidget);
        expect(find.text('Riwayat Pesanan (2)'), findsOneWidget);

        // Open Cek Data on active order
        await tester.tap(find.text('Cek Data').first);
        await tester.pumpAndSettle();

        expect(find.text('Cek Data Orderan (Customer)'), findsOneWidget);
        expect(find.text('Data Pelanggan & Lokasi'), findsOneWidget);
        expect(find.text('Detail Layanan & Pewangi'), findsOneWidget);
        expect(find.text('Kurir & Rincian Pembayaran'), findsOneWidget);
        expect(find.text('Budi Santoso'), findsWidgets);

        await tester.tap(find.text('Tutup Data Orderan'));
        await tester.pumpAndSettle();

        // Switch to 'Riwayat Pesanan (2)'
        await tester.tap(find.text('Riwayat Pesanan (2)'));
        await tester.pumpAndSettle();

        expect(find.text('ORD-202610-000'), findsOneWidget);
        expect(find.text('ORD-202610-999'), findsOneWidget);
      },
    );

    testWidgets(
      'CourierScreen displays incoming order sync, Riwayat tab, and Cek Data verification sheet',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final repo = FakeOrderRepository();
        await repo.createOrder(
          OrderModel(
            orderId: 'ORD-INCOMING-01',
            serviceId: 'sepatu',
            serviceName: 'Cuci Sepatu • Fast Clean',
            status: OrderStatus.kurirMenujuLokasi,
            scheduleText: 'Hari ini',
            estimatedPrice: 17000,
            customerName: 'Tono Wijaya',
            customerPhone: '081999888777',
            pickupAddress: 'Jl. Setiabudi No. 22',
            fragrance: 'Bubble Gum & Apel',
            treatmentOption: 'Fast Clean / Cuci Saja (Tanpa Semir & Rapikan)',
            unitPrice: 17000,
            orderMethod: 'Jemput Kurir',
            isWeightConfirmedByCourier: false,
            createdAt: DateTime.now(),
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [orderRepositoryProvider.overrideWithValue(repo)],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const CourierScreen(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        // Incoming customer order appears in Courier list
        expect(find.text('Semua (3)'), findsOneWidget);
        expect(find.text('Riwayat (2)'), findsOneWidget);
        expect(find.text('Tono Wijaya'), findsOneWidget);

        // Open Cek Data on first task
        await tester.tap(find.text('Cek Data').first);
        await tester.pumpAndSettle();

        expect(find.text('Cek Data Orderan (Kurir)'), findsOneWidget);
        expect(find.text('Data Pelanggan & Lokasi'), findsOneWidget);

        await tester.tap(find.text('Tutup Data Orderan'));
        await tester.pumpAndSettle();

        // Switch to Riwayat tab
        await tester.tap(find.text('Riwayat (2)'));
        await tester.pumpAndSettle();

        expect(find.text('TSK-000'), findsOneWidget);
        expect(find.textContaining('ORD-202610-999'), findsOneWidget);
      },
    );

    testWidgets(
      'CashierScreen displays incoming customer order, Riwayat tab, and Cek Data verification sheet',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final repo = FakeOrderRepository();
        await repo.createOrder(
          OrderModel(
            orderId: 'ORD-TOKO-NEW',
            serviceId: 'karpet',
            serviceName: 'Cuci Karpet • Vakum Saja',
            status: OrderStatus.dijemput,
            scheduleText: 'Hari ini',
            estimatedPrice: 20000,
            customerName: 'Maya Sari',
            customerPhone: '081777666555',
            pickupAddress: 'Jl. Riau No. 10',
            fragrance: 'Apple / Lemon Fresh',
            treatmentOption: 'Vakum & Bersih Debu Saja (Tanpa Cuci Basah & Rapikan)',
            unitPrice: 20000,
            orderMethod: 'Antar Sendiri',
            isWeightConfirmedByCourier: true,
            quantity: 1,
            unit: 'm²',
            createdAt: DateTime.now(),
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [orderRepositoryProvider.overrideWithValue(repo)],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const CashierScreen(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        // Synced incoming order appears in Cashier queue
        expect(find.text('Semua (4)'), findsOneWidget);
        expect(find.text('Riwayat (2)'), findsOneWidget);

        await tester.drag(find.byType(ListView).first, const Offset(0, -450));
        await tester.pumpAndSettle();
        expect(find.text('ORD-TOKO-NEW'), findsOneWidget);
        expect(find.text('Order Masuk'), findsOneWidget);

        // Open Cek Data on synced order
        await tester.tap(find.text('Cek Data').last);
        await tester.pumpAndSettle();

        expect(find.text('Cek Data Orderan (Toko)'), findsOneWidget);
        expect(find.text('Maya Sari'), findsWidgets);
        expect(find.text('081777666555'), findsOneWidget);
        expect(find.text('Apple / Lemon Fresh'), findsOneWidget);

        await tester.tap(find.text('Tutup Data Orderan'));
        await tester.pumpAndSettle();

        // Switch to Riwayat tab
        await tester.tap(find.text('Riwayat (2)'));
        await tester.pumpAndSettle();

        expect(find.text('ORD-202610-000'), findsOneWidget);
        expect(find.text('ORD-202610-999'), findsOneWidget);
      },
    );
  });
}
