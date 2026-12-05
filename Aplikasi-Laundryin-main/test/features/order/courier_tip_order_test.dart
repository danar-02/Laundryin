import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/core/theme/app_theme.dart';
import 'package:laundryin/core/widgets/status_chip.dart';
import 'package:laundryin/features/courier/presentation/courier_screen.dart';
import 'package:laundryin/features/order/data/fake_order_repository.dart';
import 'package:laundryin/features/order/domain/order_model.dart';
import 'package:laundryin/features/order/presentation/order_providers.dart';
import 'package:laundryin/features/order/presentation/service_detail_screen.dart';

void main() {
  group('OrderModel & Repository Courier Tip unit tests', () {
    test('OrderModel default tip is 0 and calculates totals correctly', () {
      final order = OrderModel(
        orderId: 'ORD-001',
        serviceId: 'kiloan',
        serviceName: 'Cuci Kiloan',
        status: OrderStatus.dicuci,
        scheduleText: 'Besok, 16.00',
        estimatedPrice: 28000,
        createdAt: DateTime.now(),
      );

      expect(order.tipCourier, 0);
      expect(order.totalEstimatedWithTip, 28000);
      expect(order.totalFinalWithTip, isNull);

      final orderWithTip = order.copyWith(tipCourier: 5000, finalPrice: 28000);
      expect(orderWithTip.tipCourier, 5000);
      expect(orderWithTip.totalEstimatedWithTip, 33000);
      expect(orderWithTip.totalFinalWithTip, 33000);
    });

    test('FakeOrderRepository updates active order tip', () async {
      final repo = FakeOrderRepository();
      final active = await repo.getActiveOrder();
      expect(active, isNotNull);

      await repo.updateCourierTip(active!.orderId, 15000);

      final updated = await repo.getActiveOrder();
      expect(updated?.tipCourier, 15000);
    });
  });

  group('ServiceDetailScreen Order Sheet tip integration test', () {
    testWidgets('shows courier tip selector and updates total in order modal', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            orderRepositoryProvider.overrideWithValue(FakeOrderRepository()),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ServiceDetailScreen(serviceId: 'kiloan'),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();

      // Tap 'Pesan Sekarang' to open order sheet
      final orderButton = find.text('Pesan Sekarang');
      expect(orderButton, findsOneWidget);
      await tester.tap(orderButton);
      await tester.pumpAndSettle();

      // Modal bottom sheet should be visible with "Konfirmasi Pesanan"
      expect(find.text('Konfirmasi Pesanan'), findsOneWidget);
      expect(find.text('🛵 Jemput Kurir'), findsOneWidget);
      expect(find.text('Tip untuk Kurir'), findsOneWidget);

      // Default selected tip is Rp2.000, minQty 3 * 7000 = 21000 + 2000 = 23000
      expect(find.text('Rp23.000'), findsOneWidget);

      // Tap on preset 'Rp5.000'
      await tester.ensureVisible(find.text('Rp5.000'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rp5.000'));
      await tester.pumpAndSettle();

      // Total is now 21000 + 5000 = 26000
      expect(find.text('Rp26.000'), findsOneWidget);

      // Switch method to 'Antar Sendiri'
      await tester.ensureVisible(find.text('🏪 Antar Sendiri'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('🏪 Antar Sendiri'));
      await tester.pumpAndSettle();

      // Tip selector should disappear for Antar Sendiri, total is 21000
      expect(find.text('Tip untuk Kurir'), findsNothing);
      expect(find.text('Rp21.000'), findsOneWidget);
    });
  });

  group('CourierScreen Tip Portal test', () {
    testWidgets('renders courier total tips and task tip badges', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const CourierScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Check header tip summary: TSK-001 (5000) + TSK-002 (10000) = 15000
      expect(find.textContaining('Total Tip: Rp15.000'), findsOneWidget);

      // Check task cards display tip badges
      expect(find.text('Tip: Rp5.000'), findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, -250));
      await tester.pumpAndSettle();

      expect(find.text('Tip: Rp10.000'), findsOneWidget);
    });
  });
}
