import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../features/order/domain/order_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_theme.dart';
import '../utils/format_rupiah.dart';
import 'app_button.dart';
import 'status_chip.dart';

/// Shared bottom sheet for Customer, Courier, and Cashier/Toko to verify
/// complete order, customer, courier, treatment, fragrance, and payment data
/// so there are no mismatches across roles.
class OrderDetailVerificationSheet {
  const OrderDetailVerificationSheet._();

  static void showFromOrderModel(
    BuildContext context,
    OrderModel order, {
    String viewerRole = 'Customer',
  }) {
    final weightText = order.courierConfirmedWeight != null
        ? '${order.courierConfirmedWeight} ${order.unit} (Di-ACC Kurir)'
        : order.isAwaitingCourierWeight
            ? 'Menunggu Timbangan Kurir'
            : '${order.quantity ?? '-'} ${order.unit}';

    final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(order.createdAt);

    show(
      context,
      viewerRole: viewerRole,
      orderId: order.orderId,
      status: order.status,
      timestampText: '$formattedDate WIB • ${order.scheduleText}',
      customerName: order.customerName,
      customerPhone: order.customerPhone,
      orderMethod: order.orderMethod,
      address: order.pickupAddress,
      notes: order.pickupNotes,
      serviceName: order.serviceName,
      treatmentOption: order.treatmentOption,
      fragrance: order.fragrance,
      weightText: weightText,
      unitPrice: order.unitPrice,
      unit: order.unit,
      courierName: order.courierName,
      paymentMethod: order.paymentMethod,
      paymentStatus: order.paymentStatus,
      promoCode: order.promoCode,
      discountAmount: order.discountAmount,
      tipAmount: order.tipCourier,
      subtotalAmount: order.finalPrice ?? order.estimatedPrice,
      totalAmount: order.grandTotal,
      isAwaitingWeight: order.isAwaitingCourierWeight,
    );
  }

  static void show(
    BuildContext context, {
    required String viewerRole,
    required String orderId,
    required OrderStatus status,
    required String timestampText,
    required String customerName,
    required String customerPhone,
    required String orderMethod,
    required String address,
    String? notes,
    required String serviceName,
    required String treatmentOption,
    required String fragrance,
    required String weightText,
    int? unitPrice,
    String unit = 'kg',
    required String courierName,
    required String paymentMethod,
    required String paymentStatus,
    String? promoCode,
    int discountAmount = 0,
    int tipAmount = 0,
    required int? subtotalAmount,
    required int? totalAmount,
    bool isAwaitingWeight = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.90,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Cek Data Orderan ($viewerRole)',
                            style: AppTextTheme.h2,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$orderId • $timestampText',
                            style: AppTextTheme.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StatusChip(status: status),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Customer Identity & Address Verification Section
                _buildSectionCard(
                  title: 'Data Pelanggan & Lokasi',
                  icon: Icons.person_pin_circle_rounded,
                  rows: [
                    _VerificationRow('Nama Customer', customerName),
                    _VerificationRow('No. Telepon', customerPhone),
                    _VerificationRow('Metode', orderMethod),
                    _VerificationRow('Alamat', address),
                    if (notes != null && notes.isNotEmpty)
                      _VerificationRow('Patokan / Catatan', notes),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),

                // Laundry Service, Package & Fragrance Verification Section
                _buildSectionCard(
                  title: 'Detail Layanan & Pewangi',
                  icon: Icons.local_laundry_service_rounded,
                  rows: [
                    _VerificationRow('Layanan', serviceName),
                    _VerificationRow('Paket Pengerjaan', treatmentOption),
                    _VerificationRow('Bau Pewangi', fragrance),
                    _VerificationRow('Berat / Jumlah', weightText),
                    if (unitPrice != null)
                      _VerificationRow(
                        'Tarif Paket',
                        '${formatRupiah(unitPrice)}/$unit',
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),

                // Courier & Payment Verification Section
                _buildSectionCard(
                  title: 'Kurir & Rincian Pembayaran',
                  icon: Icons.receipt_long_rounded,
                  rows: [
                    _VerificationRow('Kurir Bertugas', courierName),
                    _VerificationRow('Metode Bayar', paymentMethod),
                    _VerificationRow('Status Bayar', paymentStatus),
                    if (promoCode != null && promoCode.isNotEmpty)
                      _VerificationRow(
                        'Promo ($promoCode)',
                        '-${formatRupiah(discountAmount)}',
                      ),
                    if (tipAmount > 0)
                      _VerificationRow('Tip Kurir', formatRupiah(tipAmount)),
                    _VerificationRow(
                      'Biaya Cucian',
                      isAwaitingWeight || subtotalAmount == null
                          ? 'Menunggu Timbangan Kurir'
                          : formatRupiah(subtotalAmount),
                    ),
                    _VerificationRow(
                      'Total Tagihan',
                      isAwaitingWeight || totalAmount == null
                          ? 'Menunggu Timbangan Kurir'
                          : formatRupiah(totalAmount),
                      isHighlighted: true,
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),
                AppButton.primary(
                  text: 'Tutup Data Orderan',
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required List<_VerificationRow> rows,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: AppColors.primaryDark),
              const SizedBox(width: 6),
              Text(
                title,
                style: AppTextTheme.captionMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.md),
          ...rows.map(
            (r) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      r.label,
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 3,
                    child: Text(
                      r.value,
                      textAlign: TextAlign.right,
                      style: AppTextTheme.captionMedium.copyWith(
                        fontWeight:
                            r.isHighlighted ? FontWeight.bold : FontWeight.w600,
                        color: r.isHighlighted
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationRow {
  final String label;
  final String value;
  final bool isHighlighted;

  const _VerificationRow(this.label, this.value, {this.isHighlighted = false});
}
