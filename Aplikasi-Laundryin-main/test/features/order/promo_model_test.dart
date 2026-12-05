import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/features/order/domain/order_model.dart';
import 'package:laundryin/features/order/domain/promo_model.dart';
import 'package:laundryin/core/widgets/status_chip.dart';

void main() {
  group('PromoModel domain tests (C-12, C-18)', () {
    test('calculates 30% discount capped at maxDiscount', () {
      const promo = PromoModel(
        code: 'BARU30',
        title: 'Diskon Pengguna Baru 30%',
        subtitle: 'Diskon 30% s.d. Rp20.000',
        description: 'Potongan 30% s.d. Rp20.000',
        discountPercent: 30,
        maxDiscount: 20000,
        minSpend: 0,
        expiryText: '31 Des 2026',
        badgeText: 'Diskon 30%',
      );

      // Subtotal 50.000 -> 30% is 15.000 (less than 20.000 cap)
      expect(promo.calculateDiscount(50000), 15000);

      // Subtotal 100.000 -> 30% is 30.000 (capped at 20.000)
      expect(promo.calculateDiscount(100000), 20000);
    });

    test('respects minSpend threshold', () {
      const promo = PromoModel(
        code: 'KILATHEMAT',
        title: 'Diskon Express 20%',
        subtitle: 'Diskon 20%',
        description: 'Min spend Rp30.000',
        discountPercent: 20,
        maxDiscount: 15000,
        minSpend: 30000,
        expiryText: 'Minggu ini',
        badgeText: 'Express 20%',
      );

      // Subtotal 25.000 (< 30.000 minSpend) -> discount is 0
      expect(promo.calculateDiscount(25000), 0);

      // Subtotal 40.000 (>= 30.000 minSpend) -> 20% of 40.000 = 8.000
      expect(promo.calculateDiscount(40000), 8000);
    });

    test('calculates flat discount for free shipping', () {
      const promo = PromoModel(
        code: 'FREEONGKIR',
        title: 'Gratis Ongkir Jemput Antar',
        subtitle: 'Potongan ongkir flat Rp10.000',
        description: 'Min spend Rp20.000',
        minSpend: 20000,
        expiryText: 'Setiap hari',
        badgeText: 'Gratis Ongkir',
        isFreeShipping: true,
      );

      expect(promo.calculateDiscount(15000), 0); // below min spend
      expect(promo.calculateDiscount(20000), 10000); // flat 10.000
      expect(promo.calculateDiscount(80000), 10000); // flat 10.000
    });
  });

  group('OrderModel payment and promo fields tests', () {
    test('computes grandTotal taking tip and discount into account', () {
      final order = OrderModel(
        orderId: 'ORD-001',
        serviceId: 'kiloan',
        serviceName: 'Cuci Kiloan',
        status: OrderStatus.dicuci,
        scheduleText: 'Besok',
        estimatedPrice: 35000,
        tipCourier: 5000,
        paymentMethod: 'QRIS',
        paymentStatus: 'Belum Lunas',
        promoCode: 'BARU30',
        discountAmount: 10500,
        createdAt: DateTime.now(),
      );

      expect(order.isPaid, isFalse);
      expect(order.paymentMethod, 'QRIS');
      // 35.000 + 5.000 - 10.500 = 29.500
      expect(order.grandTotal, 29500);

      final paidOrder = order.copyWith(paymentStatus: 'Lunas');
      expect(paidOrder.isPaid, isTrue);
    });
  });
}
