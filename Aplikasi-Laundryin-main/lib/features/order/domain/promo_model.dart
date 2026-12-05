/// Entity representing a discount or promo voucher (C-12, C-18).
class PromoModel {
  final String code;
  final String title;
  final String subtitle;
  final String description;
  final int discountPercent; // e.g. 30 for 30%
  final int maxDiscount; // e.g. 20000
  final int minSpend; // e.g. 20000
  final String expiryText;
  final String badgeText;
  final bool isFreeShipping;

  const PromoModel({
    required this.code,
    required this.title,
    required this.subtitle,
    required this.description,
    this.discountPercent = 0,
    this.maxDiscount = 0,
    this.minSpend = 0,
    required this.expiryText,
    required this.badgeText,
    this.isFreeShipping = false,
  });

  /// Calculates discount nominal in IDR based on subtotal.
  int calculateDiscount(int subtotal) {
    if (subtotal < minSpend) return 0;
    if (isFreeShipping) {
      return 10000; // Flat free shipping discount
    }
    if (discountPercent > 0) {
      final calculated = (subtotal * discountPercent) ~/ 100;
      return (maxDiscount > 0 && calculated > maxDiscount)
          ? maxDiscount
          : calculated;
    }
    return 0;
  }
}
