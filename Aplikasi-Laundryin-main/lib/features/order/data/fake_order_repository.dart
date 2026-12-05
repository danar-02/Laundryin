import 'package:flutter/material.dart';

import '../../../core/widgets/service_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../domain/order_model.dart';
import '../domain/order_repository.dart';
import '../domain/promo_model.dart';
import '../domain/service_model.dart';

class FakeOrderRepository implements OrderRepository {
  final List<ServiceModel> _services = [
    const ServiceModel(
      id: 'kiloan',
      name: 'Cuci Kiloan',
      categoryLabel: 'LAYANAN KILOAN',
      description: 'Layanan cuci dan setrika pakaian sehari-hari secara higienis, rapi, dan wangi menggunakan deterjen premium ramah lingkungan.',
      startingPrice: 4000,
      unit: 'kg',
      etaText: '2 Hari Kerja',
      minQty: 3,
      badge: 'Paling Populer',
      ratingAvg: 4.9,
      ratingCount: 128,
      benefits: [
        'Deterjen Ramah Lingkungan',
        'Pewangi Premium Tahan Lama',
        'Setrika Uap Rapi Anti Kusut',
        'Garansi Bersih Ulang',
      ],
      note: 'Informasi Penimbangan: Berat akhir akan ditimbang ulang di outlet dan dikonfirmasi langsung lewat aplikasi.',
      icon: Icons.local_laundry_service_rounded,
      colorTheme: ServicePastelColor.blue,
      isActive: true,
    ),
    const ServiceModel(
      id: 'satuan',
      name: 'Cuci Satuan',
      categoryLabel: 'LAYANAN SATUAN',
      description: 'Perawatan khusus untuk pakaian istimewa seperti jas, kemeja batik, gaun, dan kebaya dengan perhatian detail per helai.',
      startingPrice: 8000,
      unit: 'item',
      etaText: '1-2 Hari',
      minQty: 1,
      ratingAvg: 4.8,
      ratingCount: 64,
      benefits: [
        'Pembersihan Manual Teliti',
        'Pelindung Serat Pakaian',
        'Gantungan & Plastik Pelindung',
        'Garansi Kancing & Resleting',
      ],
      note: 'Pakaian dengan payet, bordir, atau bahan sutra mohon dicantumkan pada catatan pesanan.',
      icon: Icons.dry_cleaning_rounded,
      colorTheme: ServicePastelColor.purple,
      isActive: true,
    ),
    const ServiceModel(
      id: 'express',
      name: 'Express Kilat',
      categoryLabel: 'LAYANAN CEPAT',
      description: 'Butuh cucian bersih segera? Layanan express kilat selesai dalam hitungan jam dengan prioritas pengerjaan.',
      startingPrice: 7500,
      unit: 'kg',
      etaText: '6-12 Jam',
      minQty: 3,
      badge: 'Super Cepat',
      ratingAvg: 4.9,
      ratingCount: 92,
      benefits: [
        'Prioritas Mesin Utama',
        'Selesai di Hari yang Sama',
        'Jemput & Antar Ekspres',
        'Kualitas Tetap Terjaga',
      ],
      note: 'Order express sebelum jam 10.00 WIB untuk pengantaran di malam hari.',
      icon: Icons.bolt_rounded,
      colorTheme: ServicePastelColor.amber,
      isActive: true,
    ),
    const ServiceModel(
      id: 'sepatu',
      name: 'Cuci Sepatu',
      categoryLabel: 'LAYANAN SEPATU',
      description: 'Deep cleaning dan unyellowing sepatu sneakers, kanvas, maupun kulit agar kembali bersih dan segar.',
      startingPrice: 17000,
      unit: 'psg',
      etaText: '3 Hari',
      minQty: 1,
      ratingAvg: 4.7,
      ratingCount: 45,
      benefits: [
        'Sabun Khusus Sepatu',
        'Pengering Suhu Rendah',
        'Perlindungan Anti Bakteri',
        'Bonus Silica Gel',
      ],
      note: 'Waktu pengerjaan disesuaikan dengan jenis bahan sepatu.',
      icon: Icons.roller_skating_rounded,
      colorTheme: ServicePastelColor.tosca,
      isActive: true,
    ),
    const ServiceModel(
      id: 'karpet',
      name: 'Cuci Karpet',
      categoryLabel: 'LAYANAN RUMAH',
      description: 'Pencucian karpet rumah dan sajadah dengan vacuum berkekuatan tinggi serta formula penghilang tungau dan bau apek.',
      startingPrice: 20000,
      unit: 'm²',
      etaText: '4 Hari',
      minQty: 1,
      ratingAvg: 4.8,
      ratingCount: 38,
      benefits: [
        'Sedot Debu Mendalam',
        'Pembasmi Kutu & Tungau',
        'Aroma Wangi Tahan Lama',
        'Kemasan Plastik Tebal',
      ],
      note: 'Perhitungan harga berdasarkan luas (panjang x lebar dalam meter persegi).',
      icon: Icons.layers_rounded,
      colorTheme: ServicePastelColor.green,
      isActive: true,
    ),
    const ServiceModel(
      id: 'selimut',
      name: 'Cuci Selimut',
      categoryLabel: 'LAYANAN RUMAH',
      description: 'Cuci bed cover, selimut bulu, dan sprei ukuran king/queen hingga bersih, harum, dan bebas kuman.',
      startingPrice: 14000,
      unit: 'item',
      etaText: '2 Hari',
      minQty: 1,
      ratingAvg: 4.8,
      ratingCount: 24,
      benefits: [
        'Mesin Kapasitas Besar',
        'Pelembut Ekstra Lembut',
        'Bebas Alergen & Debu',
        'Kemasan Khusus Bedding',
      ],
      note: 'Cuci bed cover, sprei, dan selimut bersih wangi bebas debu & tungau.',
      icon: Icons.bed_rounded,
      colorTheme: ServicePastelColor.rose,
      isActive: true,
    ),
  ];

  final List<PromoModel> _promos = const [
    PromoModel(
      code: 'BARU30',
      title: 'Diskon Pengguna Baru 30%',
      subtitle: 'Diskon 30% hingga Rp20.000',
      description: 'Potongan spesial 30% hingga Rp20.000 untuk pengguna baru tanpa minimal transaksi.',
      discountPercent: 30,
      maxDiscount: 20000,
      minSpend: 0,
      expiryText: 'Berlaku s.d. 31 Des 2026',
      badgeText: 'Diskon 30%',
    ),
    PromoModel(
      code: 'FREEONGKIR',
      title: 'Gratis Ongkir Jemput Antar',
      subtitle: 'Potongan ongkir flat Rp10.000',
      description: 'Bebas ongkos kirim jemput dan antar untuk pesanan kiloan atau satuan minimal Rp20.000.',
      minSpend: 20000,
      expiryText: 'Berlaku setiap hari',
      badgeText: 'Gratis Ongkir',
      isFreeShipping: true,
    ),
    PromoModel(
      code: 'KILATHEMAT',
      title: 'Diskon Express 20%',
      subtitle: 'Diskon 20% khusus Express Kilat',
      description: 'Potongan 20% hingga Rp15.000 untuk layanan Express Kilat selesai 6-12 jam dengan minimal transaksi Rp30.000.',
      discountPercent: 20,
      maxDiscount: 15000,
      minSpend: 30000,
      expiryText: 'Berlaku s.d. Minggu ini',
      badgeText: 'Express 20%',
    ),
    PromoModel(
      code: 'LAUNDRYHEMAT',
      title: 'Diskon Hemat Rp10.000',
      subtitle: 'Potongan langsung Rp10.000',
      description: 'Diskon langsung Rp10.000 untuk semua layanan dengan minimal transaksi Rp40.000.',
      discountPercent: 0,
      maxDiscount: 10000,
      minSpend: 40000,
      expiryText: 'Berlaku s.d. Akhir Bulan',
      badgeText: 'Hemat Rp10rb',
    ),
  ];

  // ignore: prefer_final_fields — field is mutated by updateCourierTip / updateOrderPayment
  OrderModel? _activeOrder = OrderModel(
    orderId: 'ORD-202610-001',
    serviceId: 'kiloan',
    serviceName: 'Cuci Kiloan (4 kg)',
    status: OrderStatus.dicuci,
    scheduleText: 'Estimasi selesai: Besok, 16.00 WIB',
    estimatedPrice: 28000,
    tipCourier: 5000,
    paymentMethod: 'Tunai (COD)',
    paymentStatus: 'Belum Lunas',
    promoCode: 'BARU30',
    discountAmount: 8400,
    pickupAddress: 'Jl. Merpati No. 12, Sukajadi',
    pickupNotes: 'Pagar abu-abu, bel rumah di pagar depan',
    orderMethod: 'Jemput Kurir',
    courierConfirmedWeight: 4.0,
    isWeightConfirmedByCourier: true,
    fragrance: 'Snappy & Philux',
    treatmentOption: 'Cuci + Setrika + Rapikan',
    unitPrice: 7000,
    customerName: 'Budi Santoso',
    customerPhone: '081298765432',
    courierName: 'Bambang (Kurir 1)',
    quantity: 4,
    unit: 'kg',
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
  );

  late final List<OrderModel> _orderHistory = [
    ?_activeOrder,
    OrderModel(
      orderId: 'ORD-202610-000',
      serviceId: 'satuan',
      serviceName: 'Cuci Satuan (2 item jas)',
      status: OrderStatus.selesai,
      scheduleText: 'Selesai kemarin, 17.30 WIB',
      estimatedPrice: 30000,
      finalPrice: 30000,
      tipCourier: 5000,
      paymentMethod: 'QRIS',
      paymentStatus: 'Lunas',
      pickupAddress: 'Jl. Merpati No. 12, Sukajadi',
      pickupNotes: 'Titip ke asisten rumah tangga jika tidak ada',
      orderMethod: 'Jemput Kurir',
      courierConfirmedWeight: 2.0,
      isWeightConfirmedByCourier: true,
      fragrance: 'Downy (Red/Mystique)',
      treatmentOption: 'Cuci + Setrika + Rapikan (Komplit)',
      unitPrice: 15000,
      customerName: 'Budi Santoso',
      customerPhone: '081298765432',
      courierName: 'Bambang (Kurir 1)',
      quantity: 2,
      unit: 'item',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    OrderModel(
      orderId: 'ORD-202610-999',
      serviceId: 'sepatu',
      serviceName: 'Cuci Sepatu (1 psg)',
      status: OrderStatus.selesai,
      scheduleText: 'Selesai 5 hari lalu',
      estimatedPrice: 25000,
      finalPrice: 25000,
      tipCourier: 2000,
      paymentMethod: 'Transfer Bank',
      paymentStatus: 'Lunas',
      pickupAddress: 'Gedung Graha Lt. 3, Sudirman',
      pickupNotes: 'Lobby Selatan',
      orderMethod: 'Jemput Kurir',
      courierConfirmedWeight: 1.0,
      isWeightConfirmedByCourier: true,
      fragrance: 'Bubble Gum & Apel',
      treatmentOption: 'Deep Clean + Semir & Rapikan (Komplit)',
      unitPrice: 25000,
      customerName: 'Budi Santoso',
      customerPhone: '081298765432',
      courierName: 'Agus (Kurir 2)',
      quantity: 1,
      unit: 'psg',
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
  ];

  void _updateOrderRecord(String orderId, OrderModel Function(OrderModel) updater) {
    if (_activeOrder?.orderId == orderId) {
      _activeOrder = updater(_activeOrder!);
    }
    final idx = _orderHistory.indexWhere((o) => o.orderId == orderId);
    if (idx != -1) {
      _orderHistory[idx] = updater(_orderHistory[idx]);
    }
  }

  @override
  Future<List<ServiceModel>> getServices() async {
    return _services;
  }

  @override
  Future<ServiceModel?> getServiceById(String id) async {
    try {
      return _services.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<OrderModel?> getActiveOrder() async {
    return _activeOrder;
  }

  @override
  Future<List<OrderModel>> getOrderHistory() async {
    return List.unmodifiable(_orderHistory);
  }

  @override
  Future<void> updateCourierTip(String orderId, int tipAmount) async {
    _updateOrderRecord(orderId, (o) => o.copyWith(tipCourier: tipAmount));
  }

  @override
  Future<List<PromoModel>> getPromos() async {
    return _promos;
  }

  @override
  Future<PromoModel?> getPromoByCode(String code) async {
    try {
      return _promos.firstWhere(
        (p) => p.code.toUpperCase() == code.trim().toUpperCase(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> updateOrderPayment(
    String orderId, {
    required String method,
    required String status,
  }) async {
    _updateOrderRecord(
      orderId,
      (o) => o.copyWith(paymentMethod: method, paymentStatus: status),
    );
  }

  @override
  Future<void> confirmCourierWeight(
    String orderId,
    double weightKg, {
    int? calculatedPrice,
  }) async {
    _updateOrderRecord(orderId, (o) {
      final unitRate = o.unitPrice ?? 7000;
      final basePrice = calculatedPrice ?? (weightKg * unitRate).round();
      final optionName = o.treatmentOption;
      return o.copyWith(
        serviceName: '$optionName ($weightKg ${o.unit})',
        estimatedPrice: basePrice,
        finalPrice: basePrice,
        courierConfirmedWeight: weightKg,
        isWeightConfirmedByCourier: true,
        status: OrderStatus.ditimbang,
      );
    });
  }

  @override
  Future<void> createOrder(OrderModel order) async {
    _activeOrder = order;
    _orderHistory.removeWhere((o) => o.orderId == order.orderId);
    _orderHistory.insert(0, order);
  }
}
