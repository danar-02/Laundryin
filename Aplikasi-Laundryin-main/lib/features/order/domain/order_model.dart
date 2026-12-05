import '../../../core/widgets/status_chip.dart';

class OrderModel {
  final String orderId;
  final String serviceId;
  final String serviceName;
  final OrderStatus status;
  final String scheduleText;
  final int estimatedPrice;
  final int? finalPrice;
  final int tipCourier;
  final String paymentMethod; // e.g. 'Tunai (COD)', 'QRIS', 'E-Wallet', 'Transfer Bank'
  final String paymentStatus; // e.g. 'Belum Lunas', 'Lunas'
  final String? promoCode;
  final int discountAmount;
  final String pickupAddress;
  final String? pickupNotes;
  final String orderMethod; // e.g. 'Jemput Kurir', 'Antar Sendiri'
  final double? courierConfirmedWeight;
  final bool isWeightConfirmedByCourier;
  final String fragrance;
  final String treatmentOption;
  final int? unitPrice;
  final String customerName;
  final String customerPhone;
  final String courierName;
  final int? quantity;
  final String unit;
  final DateTime createdAt;

  const OrderModel({
    required this.orderId,
    required this.serviceId,
    required this.serviceName,
    required this.status,
    required this.scheduleText,
    required this.estimatedPrice,
    this.finalPrice,
    this.tipCourier = 0,
    this.paymentMethod = 'Tunai (COD)',
    this.paymentStatus = 'Belum Lunas',
    this.promoCode,
    this.discountAmount = 0,
    this.pickupAddress = 'Jl. Merpati No. 12, Sukajadi',
    this.pickupNotes,
    this.orderMethod = 'Jemput Kurir',
    this.courierConfirmedWeight,
    this.isWeightConfirmedByCourier = false,
    this.fragrance = 'Snappy & Philux',
    this.treatmentOption = 'Cuci + Setrika + Rapikan',
    this.unitPrice,
    this.customerName = 'Budi Santoso',
    this.customerPhone = '081298765432',
    this.courierName = 'Bambang (Kurir 1)',
    this.quantity,
    this.unit = 'kg',
    required this.createdAt,
  });

  /// Whether the order is awaiting courier weight confirmation.
  bool get isAwaitingCourierWeight =>
      orderMethod == 'Jemput Kurir' && !isWeightConfirmedByCourier;

  /// Total estimated price including courier tip.
  int get totalEstimatedWithTip => estimatedPrice + tipCourier;

  /// Total final price including courier tip, if final price has been determined by cashier.
  int? get totalFinalWithTip =>
      finalPrice != null ? finalPrice! + tipCourier : null;

  /// Grand total taking into account estimated/final price, tip, and discount.
  int get grandTotal =>
      ((finalPrice ?? estimatedPrice) + tipCourier - discountAmount)
          .clamp(0, 999999999);

  /// Whether the payment has been completed.
  bool get isPaid => paymentStatus.toLowerCase() == 'lunas';

  OrderModel copyWith({
    String? orderId,
    String? serviceId,
    String? serviceName,
    OrderStatus? status,
    String? scheduleText,
    int? estimatedPrice,
    int? finalPrice,
    int? tipCourier,
    String? paymentMethod,
    String? paymentStatus,
    String? promoCode,
    int? discountAmount,
    String? pickupAddress,
    String? pickupNotes,
    String? orderMethod,
    double? courierConfirmedWeight,
    bool? isWeightConfirmedByCourier,
    String? fragrance,
    String? treatmentOption,
    int? unitPrice,
    String? customerName,
    String? customerPhone,
    String? courierName,
    int? quantity,
    String? unit,
    DateTime? createdAt,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      status: status ?? this.status,
      scheduleText: scheduleText ?? this.scheduleText,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      finalPrice: finalPrice ?? this.finalPrice,
      tipCourier: tipCourier ?? this.tipCourier,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      promoCode: promoCode ?? this.promoCode,
      discountAmount: discountAmount ?? this.discountAmount,
      pickupAddress: pickupAddress ?? this.pickupAddress,
      pickupNotes: pickupNotes ?? this.pickupNotes,
      orderMethod: orderMethod ?? this.orderMethod,
      courierConfirmedWeight: courierConfirmedWeight ?? this.courierConfirmedWeight,
      isWeightConfirmedByCourier: isWeightConfirmedByCourier ?? this.isWeightConfirmedByCourier,
      fragrance: fragrance ?? this.fragrance,
      treatmentOption: treatmentOption ?? this.treatmentOption,
      unitPrice: unitPrice ?? this.unitPrice,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      courierName: courierName ?? this.courierName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
