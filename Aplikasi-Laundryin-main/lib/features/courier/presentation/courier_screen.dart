import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_theme.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/in_app_chat_sheet.dart';
import '../../../core/widgets/order_detail_verification_sheet.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/domain/user_entity.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../order/domain/order_model.dart';
import '../../order/presentation/order_providers.dart';

/// Screen for Courier portal (K-01 to K-04).
class CourierScreen extends ConsumerStatefulWidget {
  const CourierScreen({super.key});

  @override
  ConsumerState<CourierScreen> createState() => _CourierScreenState();
}

class _CourierScreenState extends ConsumerState<CourierScreen> {
  int _selectedFilter = 0; // 0: Semua, 1: Jemput, 2: Antar, 3: Riwayat

  final List<Map<String, dynamic>> _tasks = [
    {
      'id': 'TSK-001',
      'orderId': 'ORD-202610-001',
      'type': 'Jemput',
      'customerName': 'Budi Santoso',
      'phone': '081298765432',
      'address': 'Jl. Anggrek No. 15, Sukajadi',
      'notes': 'Pagar hitam, samping warung kelontong',
      'time': '10.00 - 12.00 WIB',
      'service': 'Cuci Kiloan',
      'status': OrderStatus.kurirMenujuLokasi,
      'tip': 5000,
      'isCompleted': false,
      'paymentStatus': 'Belum Lunas',
      'paymentMethod': 'Tunai (COD)',
      'totalAmount': 33000,
      'weightKg': null,
      'isWeightConfirmed': false,
      'pricePerKg': 7000,
      'discountAmount': 0,
      'fragrance': 'Snappy & Philux',
      'treatmentOption': 'Cuci + Setrika + Rapikan',
    },
    {
      'id': 'TSK-002',
      'orderId': 'ORD-202610-002',
      'type': 'Antar',
      'customerName': 'Siti Rahma',
      'phone': '081345678912',
      'address': 'Jl. Flamboyan No. 8, Pasteur',
      'notes': 'Titip di satpam pos 2 jika tidak ada orang',
      'time': '13.00 - 15.00 WIB',
      'service': 'Cuci Satuan (3 item jas)',
      'status': OrderStatus.dalamPengantaran,
      'tip': 10000,
      'isCompleted': false,
      'paymentStatus': 'Lunas',
      'paymentMethod': 'QRIS',
      'totalAmount': 55000,
      'weightKg': 3.0,
      'isWeightConfirmed': true,
      'pricePerKg': 15000,
      'discountAmount': 0,
      'fragrance': 'Downy (Red/Mystique)',
      'treatmentOption': 'Cuci + Setrika + Rapikan',
    },
  ];

  final List<Map<String, dynamic>> _seededHistoryTasks = [
    {
      'id': 'TSK-000',
      'orderId': 'ORD-202610-000',
      'type': 'Antar',
      'customerName': 'Budi Santoso',
      'phone': '081298765432',
      'address': 'Jl. Merpati No. 12, Sukajadi',
      'notes': 'Titip ke asisten rumah tangga jika tidak ada',
      'time': 'Kemarin, 17.30 WIB',
      'service': 'Cuci Satuan (2 item jas)',
      'status': OrderStatus.selesai,
      'tip': 5000,
      'isCompleted': true,
      'paymentStatus': 'Lunas',
      'paymentMethod': 'QRIS',
      'totalAmount': 35000,
      'weightKg': 2.0,
      'isWeightConfirmed': true,
      'pricePerKg': 15000,
      'discountAmount': 0,
      'fragrance': 'Downy (Red/Mystique)',
      'treatmentOption': 'Cuci + Setrika + Rapikan (Komplit)',
    },
  ];

  Map<String, dynamic> _orderModelToCourierTask(OrderModel order) {
    return {
      'id': 'IN-${order.orderId}',
      'orderId': order.orderId,
      'type': order.orderMethod == 'Jemput Kurir' ? 'Jemput' : 'Antar',
      'customerName': order.customerName,
      'phone': order.customerPhone,
      'address': order.pickupAddress,
      'notes': order.pickupNotes ?? '',
      'time': order.scheduleText,
      'service': order.serviceName,
      'status': order.status,
      'tip': order.tipCourier,
      'isCompleted': order.status == OrderStatus.selesai,
      'paymentStatus': order.paymentStatus,
      'paymentMethod': order.paymentMethod,
      'totalAmount': order.grandTotal,
      'weightKg': order.courierConfirmedWeight,
      'isWeightConfirmed': order.isWeightConfirmedByCourier,
      'pricePerKg': order.unitPrice ?? 7000,
      'discountAmount': order.discountAmount,
      'fragrance': order.fragrance,
      'treatmentOption': order.treatmentOption,
      'promoCode': order.promoCode,
      'isFromIncomingSync': true,
    };
  }

  void _openCourierTaskVerification(Map<String, dynamic> task) {
    OrderDetailVerificationSheet.show(
      context,
      viewerRole: 'Kurir',
      orderId: task['orderId'] as String? ?? task['id'] as String,
      status: task['status'] as OrderStatus,
      timestampText: task['time'] as String? ?? '-',
      customerName: task['customerName'] as String? ?? '-',
      customerPhone: task['phone'] as String? ?? '-',
      orderMethod: task['type'] == 'Jemput' ? 'Jemput Kurir' : 'Antar ke Customer',
      address: task['address'] as String? ?? '-',
      notes: task['notes'] as String?,
      serviceName: task['service'] as String? ?? '-',
      treatmentOption:
          task['treatmentOption'] as String? ?? 'Cuci + Setrika + Rapikan',
      fragrance: task['fragrance'] as String? ?? 'Snappy & Philux',
      weightText: task['weightKg'] != null
          ? '${task['weightKg']} kg'
          : 'Menunggu Timbangan Kurir',
      unitPrice: task['pricePerKg'] as int?,
      unit: 'kg',
      courierName: 'Bambang (Kurir 1)',
      paymentMethod: task['paymentMethod'] as String? ?? 'Tunai (COD)',
      paymentStatus: task['paymentStatus'] as String? ?? 'Belum Lunas',
      promoCode: task['promoCode'] as String?,
      discountAmount: task['discountAmount'] as int? ?? 0,
      tipAmount: task['tip'] as int? ?? 0,
      subtotalAmount: task['totalAmount'] as int?,
      totalAmount: task['totalAmount'] as int?,
      isAwaitingWeight:
          task['type'] == 'Jemput' && task['isWeightConfirmed'] != true,
    );
  }

  void _showCourierWeightModal(int index) {
    final task = _tasks[index];
    final pricePerKg = (task['pricePerKg'] as int?) ?? 7000;
    final discount = (task['discountAmount'] as int?) ?? 0;
    final tip = (task['tip'] as int?) ?? 0;

    double selectedWeight = (task['weightKg'] as double?) ?? 4.0;
    final weightController = TextEditingController(
      text: selectedWeight == selectedWeight.roundToDouble()
          ? selectedWeight.toInt().toString()
          : selectedWeight.toString(),
    );

    final presetWeights = [3.0, 4.0, 4.5, 5.0, 6.0, 7.5, 10.0];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final subtotal = (selectedWeight * pricePerKg).round();
          final grandTotal = (subtotal + tip - discount).clamp(0, 999999999);

          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.90,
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
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: AppRadius.cardRadius,
                          ),
                          child: const Icon(
                            Icons.scale_rounded,
                            color: AppColors.primaryDark,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Timbang & ACC Berat Cucian', style: AppTextTheme.h2),
                              Text(
                                '${task['id']} • Pelanggan: ${task['customerName']}',
                                style: AppTextTheme.caption.copyWith(color: AppColors.textSecondary),
                              ),
                              if (task['treatmentOption'] != null || task['fragrance'] != null)
                                Text(
                                  '${task['treatmentOption'] ?? task['service']} • Pewangi: ${task['fragrance'] ?? '-'}',
                                  style: AppTextTheme.caption.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: AppRadius.cardRadius,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.primaryDark),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Harga belum ditentukan sebelum kurir menimbang. Pilih atau ketik berat aktual cucian saat mengambil di tempat pelanggan.',
                              style: AppTextTheme.caption.copyWith(fontSize: 11, height: 1.3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Pilihan Cepat Berat Cucian (kg):',
                      style: AppTextTheme.captionMedium.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: presetWeights.map((w) {
                        final isSelected = selectedWeight == w;
                        return ChoiceChip(
                          label: Text('${w == w.roundToDouble() ? w.toInt() : w} kg'),
                          selected: isSelected,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppColors.textPrimary,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          onSelected: (val) {
                            if (val) {
                              setModalState(() {
                                selectedWeight = w;
                                weightController.text = w == w.roundToDouble() ? w.toInt().toString() : w.toString();
                              });
                            }
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Atau Input Berat Kustom (kg):',
                      style: AppTextTheme.captionMedium.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        suffixText: 'kg',
                        hintText: 'Contoh: 4.5',
                        prefixIcon: Icon(Icons.fitness_center_rounded),
                      ),
                      onChanged: (val) {
                        final parsed = double.tryParse(val.replaceAll(',', '.'));
                        if (parsed != null && parsed > 0) {
                          setModalState(() {
                            selectedWeight = parsed;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    // Live Calculation Breakdown
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: AppRadius.cardRadius,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Tarif Layanan', style: AppTextTheme.caption),
                              Text('${formatRupiah(pricePerKg)} / kg', style: AppTextTheme.captionMedium),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Biaya Cucian ($selectedWeight kg)', style: AppTextTheme.caption),
                              Text(formatRupiah(subtotal), style: AppTextTheme.captionMedium.copyWith(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          if (discount > 0) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Diskon Promo', style: AppTextTheme.caption.copyWith(color: AppColors.success)),
                                Text('-${formatRupiah(discount)}', style: AppTextTheme.captionMedium.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                          if (tip > 0) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Tip Kurir', style: AppTextTheme.caption.copyWith(color: AppColors.primaryDark)),
                                Text('+${formatRupiah(tip)}', style: AppTextTheme.captionMedium.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ],
                          const Divider(height: AppSpacing.md),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Total Tagihan', style: AppTextTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold)),
                              Text(
                                formatRupiah(grandTotal),
                                style: AppTextTheme.h2.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppButton.primary(
                      text: 'ACC & Konfirmasi Berat Cucian',
                      icon: Icons.check_circle_rounded,
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        Navigator.of(ctx).pop();
                        setState(() {
                          _tasks[index]['weightKg'] = selectedWeight;
                          _tasks[index]['isWeightConfirmed'] = true;
                          _tasks[index]['totalAmount'] = grandTotal;
                          _tasks[index]['service'] = 'Cuci Kiloan ($selectedWeight kg)';
                        });

                        await ref.read(orderRepositoryProvider).confirmCourierWeight(
                          task['orderId'] as String? ?? 'ORD-202610-001',
                          selectedWeight,
                          calculatedPrice: subtotal,
                        );
                        ref.invalidate(activeOrderProvider);
                        ref.invalidate(orderHistoryProvider);

                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Berat $selectedWeight kg berhasil di-ACC! Total tagihan ${formatRupiah(grandTotal)} telah diperbarui di aplikasi.',
                            ),
                            backgroundColor: AppColors.success,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _completeTask(int index) {
    final task = _tasks[index];
    final tip = (task['tip'] as int?) ?? 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text('Konfirmasi Bukti Tugas', style: AppTextTheme.h2),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Unggah foto bukti pakaian untuk menyelesaikan tugas ini.',
              style: AppTextTheme.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.md),

            // Tip Information Callout for Courier
            if (tip > 0) ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(color: AppColors.primary),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.volunteer_activism_rounded,
                      color: AppColors.primaryDark,
                      size: 24,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Apresiasi Pelanggan: ${formatRupiah(tip)}',
                            style: AppTextTheme.captionMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          Text(
                            'Tip ini telah ditambahkan ke penghasilan kurirmu.',
                            style: AppTextTheme.caption.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            if (task['type'] == 'Jemput') ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: task['isWeightConfirmed'] == true
                      ? AppColors.successLight
                      : const Color(0xFFFEF3C7),
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(
                    color: task['isWeightConfirmed'] == true
                        ? AppColors.success.withValues(alpha: 0.5)
                        : Colors.amber.shade700,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      task['isWeightConfirmed'] == true
                          ? Icons.verified_rounded
                          : Icons.scale_rounded,
                      color: task['isWeightConfirmed'] == true
                          ? AppColors.success
                          : Colors.brown.shade800,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task['isWeightConfirmed'] == true
                                ? 'Berat Di-ACC: ${task['weightKg']} kg (${formatRupiah(task['totalAmount'] as int? ?? 0)})'
                                : 'Bobot Belum Di-ACC Kurir',
                            style: AppTextTheme.captionMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: task['isWeightConfirmed'] == true
                                  ? AppColors.success
                                  : Colors.brown.shade900,
                            ),
                          ),
                          Text(
                            task['isWeightConfirmed'] == true
                                ? 'Berat sudah tercatat resmi di aplikasi.'
                                : 'Timbang cucian pelanggan untuk menetapkan berat & harga.',
                            style: AppTextTheme.caption.copyWith(
                              fontSize: 11,
                              color: task['isWeightConfirmed'] == true
                                  ? AppColors.textSecondary
                                  : Colors.brown.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        _showCourierWeightModal(index);
                      },
                      child: Text(
                        task['isWeightConfirmed'] == true ? 'Ubah' : 'Timbang',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            // Payment Status & COD Callout
            if (task['paymentStatus'] == 'Lunas') ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.successLight,
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.success,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Pembayaran LUNAS via ${task['paymentMethod']} (Tidak perlu tagih uang)',
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.warningLight,
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(color: AppColors.warning),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.payments_rounded,
                      color: AppColors.warning,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task['type'] == 'Jemput' && task['isWeightConfirmed'] != true
                                ? 'Tagihan Tunai (COD): Menunggu Timbangan Kurir'
                                : 'Tagihan Tunai (COD): ${formatRupiah(task['totalAmount'] as int? ?? 0)}',
                            style: AppTextTheme.captionMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Terima uang tunai fisik. Konfirmasi bukti penerimaan akan dikirimkan ke Admin Kasir.',
                            style: AppTextTheme.caption.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              // Cash Confirmation Section
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.verified_user_rounded, size: 16, color: AppColors.primary),
                        const SizedBox(width: 6),
                        Text(
                          'Konfirmasi Setoran Tunai ke Kasir',
                          style: AppTextTheme.captionMedium.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Uang tunai diterima: ${formatRupiah(task['totalAmount'] as int? ?? 0)} (Siap diserahkan ke Kasir)',
                      style: AppTextTheme.caption.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            Container(
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: AppRadius.cardRadius,
                border: Border.all(
                  color: AppColors.border,
                  style: BorderStyle.solid,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_a_photo_rounded,
                    size: 36,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Ambil / Pilih Foto (1-4 foto)',
                    style: AppTextTheme.captionMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton.primary(
              text: 'Selesaikan Tugas',
              onPressed: () {
                Navigator.of(ctx).pop();
                final isCash = task['paymentMethod'] != 'QRIS' && task['paymentStatus'] != 'Lunas';
                setState(() {
                  _tasks[index]['isCompleted'] = true;
                  if (isCash) {
                    _tasks[index]['paymentStatus'] = 'Menunggu Konfirmasi Kasir';
                    _tasks[index]['cashDepositSubmitted'] = true;
                    _tasks[index]['cashDepositAmount'] = task['totalAmount'];
                    _tasks[index]['cashDepositNote'] = 'Uang tunai diserahkan ke kasir outlet';
                  } else {
                    _tasks[index]['paymentStatus'] = 'Lunas';
                  }
                });
                final tipMsg = tip > 0
                    ? ' (+${formatRupiah(tip)} Tip diterima!)'
                    : '';
                final depositMsg = isCash ? ' Bukti setoran tunai dikirim ke Admin Kasir.' : '';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Tugas ${task['id']} berhasil diselesaikan!$depositMsg$tipMsg',
                    ),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    ),
  );
}

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun Kurir?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () async {
              Navigator.of(ctx).pop();
              await ref.read(authStateProvider.notifier).signOut();
              if (mounted) context.go('/login');
            },
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  int _ensureTaskInList(Map<String, dynamic> task) {
    final existingIdx = _tasks.indexWhere((t) => t['id'] == task['id']);
    if (existingIdx != -1) return existingIdx;
    _tasks.add(task);
    return _tasks.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).user;
    final repoHistory =
        ref.watch(orderHistoryProvider).asData?.value ?? const <OrderModel>[];

    final newIncomingTasks = repoHistory
        .where((o) =>
            o.orderId != 'ORD-202610-001' &&
            o.orderId != 'ORD-202610-002' &&
            o.orderId != 'ORD-202610-000' &&
            o.orderId != 'ORD-202610-999' &&
            o.status != OrderStatus.selesai &&
            o.orderMethod == 'Jemput Kurir' &&
            !_tasks.any((t) => t['orderId'] == o.orderId))
        .map(_orderModelToCourierTask)
        .toList();

    final activeAndNewTasks = [..._tasks, ...newIncomingTasks];
    final jemputCount =
        activeAndNewTasks.where((t) => t['type'] == 'Jemput').length;
    final antarCount =
        activeAndNewTasks.where((t) => t['type'] == 'Antar').length;

    final repoCompletedTasks = repoHistory
        .where((o) =>
            o.status == OrderStatus.selesai &&
            o.orderId != 'ORD-202610-000' &&
            !_tasks.any((t) => t['orderId'] == o.orderId))
        .map(_orderModelToCourierTask)
        .toList();

    final historyTasks = [
      ..._tasks.where((t) => t['isCompleted'] == true),
      ...repoCompletedTasks,
      ..._seededHistoryTasks,
    ];

    final totalTips = activeAndNewTasks.fold<int>(
      0,
      (sum, t) => sum + ((t['tip'] as int?) ?? 0),
    );

    final filtered = _selectedFilter == 3
        ? historyTasks
        : activeAndNewTasks.where((t) {
            if (_selectedFilter == 1) return t['type'] == 'Jemput';
            if (_selectedFilter == 2) return t['type'] == 'Antar';
            return true;
          }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        title: Text(
          'Portal Kurir',
          style: AppTextTheme.h3.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded, color: Colors.white),
            tooltip: 'Ganti Role ke Customer',
            onPressed: () async {
              await ref
                  .read(authStateProvider.notifier)
                  .switchRole(UserRole.customer);
              if (context.mounted) context.go('/home');
            },
          ),
          TextButton.icon(
            icon: const Icon(
              Icons.logout_rounded,
              color: Colors.white,
              size: 18,
            ),
            label: const Text(
              'Keluar',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            onPressed: _showLogoutDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Courier Header Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              decoration: const BoxDecoration(
                color: AppColors.primaryDark,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: const Icon(
                      Icons.delivery_dining_rounded,
                      size: 32,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Kurir Expres Laundry',
                          style: AppTextTheme.h3.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.25),
                                borderRadius: AppRadius.pillRadius,
                              ),
                              child: Text(
                                'Role: Kurir',
                                style: AppTextTheme.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '${_tasks.where((t) => !(t['isCompleted'] as bool)).length} tugas aktif',
                              style: AppTextTheme.caption.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: AppRadius.pillRadius,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.volunteer_activism_rounded,
                                size: 13,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Total Tip: ${formatRupiah(totalTips)}',
                                style: AppTextTheme.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Filter Tabs
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: Row(
                children: [
                  _buildFilterChip(0, 'Semua (${activeAndNewTasks.length})'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(1, 'Jemput ($jemputCount)'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(2, 'Antar ($antarCount)'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(3, 'Riwayat (${historyTasks.length})'),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Task List
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'Tidak ada tugas pada filter ini.',
                        style: AppTextTheme.body.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenPadding,
                        vertical: AppSpacing.xs,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final task = filtered[index];
                        final isCompleted = task['isCompleted'] as bool;

                        return Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.cardRadius,
                            border: Border.all(color: AppColors.border),
                            boxShadow: AppShadows.card,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: task['type'] == 'Jemput'
                                              ? AppColors.primaryLight
                                              : AppColors.accentLight,
                                          borderRadius: AppRadius.pillRadius,
                                        ),
                                        child: Text(
                                          task['type'] as String,
                                          style: AppTextTheme.caption.copyWith(
                                            color: task['type'] == 'Jemput'
                                                ? AppColors.primaryDark
                                                : AppColors.accentDark,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Text(
                                        task['id'] as String,
                                        style: AppTextTheme.caption.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (isCompleted)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.successLight,
                                        borderRadius: AppRadius.pillRadius,
                                      ),
                                      child: Text(
                                        'Selesai',
                                        style: AppTextTheme.caption.copyWith(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    )
                                  else
                                    StatusChip(
                                      status: task['status'] as OrderStatus,
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    task['customerName'] as String,
                                    style: AppTextTheme.h3,
                                  ),
                                  if ((task['tip'] as int? ?? 0) > 0)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryLight,
                                        borderRadius: AppRadius.pillRadius,
                                        border: Border.all(
                                          color: AppColors.primary,
                                          width: 0.5,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.volunteer_activism_rounded,
                                            size: 12,
                                            color: AppColors.primaryDark,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Tip: ${formatRupiah(task['tip'] as int)}',
                                            style: AppTextTheme.caption
                                                .copyWith(
                                                  color: AppColors.primaryDark,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 11,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    size: 16,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      task['address'] as String,
                                      style: AppTextTheme.captionMedium
                                          .copyWith(
                                            color: AppColors.textSecondary,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              if (task['notes'] != null &&
                                  (task['notes'] as String).isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.note_alt_outlined,
                                      size: 14,
                                      color: AppColors.primaryDark,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        'Patokan: "${task['notes']}"',
                                        style: AppTextTheme.caption.copyWith(
                                          color: AppColors.primaryDark,
                                          fontSize: 11,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: AppSpacing.xxs),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.access_time_rounded,
                                    size: 16,
                                    color: AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      '${task['time']} • Pewangi: ${task['fragrance'] ?? 'Snappy & Philux'}',
                                      style: AppTextTheme.caption.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: task['paymentStatus'] == 'Lunas'
                                          ? AppColors.successLight
                                          : AppColors.warningLight,
                                      borderRadius: AppRadius.pillRadius,
                                      border: Border.all(
                                        color: task['paymentStatus'] == 'Lunas'
                                            ? AppColors.success.withValues(
                                                alpha: 0.5,
                                              )
                                            : AppColors.warning,
                                        width: 0.5,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          task['paymentStatus'] == 'Lunas'
                                              ? Icons.check_circle_rounded
                                              : Icons.payments_rounded,
                                          size: 12,
                                          color:
                                              task['paymentStatus'] == 'Lunas'
                                              ? AppColors.success
                                              : AppColors.warning,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          task['paymentStatus'] == 'Lunas'
                                              ? 'Lunas (${task['paymentMethod'] ?? 'QRIS'})'
                                              : task['paymentStatus'] == 'Menunggu Konfirmasi Kasir'
                                                  ? 'Setoran: Menunggu Kasir'
                                                  : task['type'] == 'Jemput' && task['isWeightConfirmed'] != true
                                                      ? 'Tagih Tunai: Menunggu Timbangan Kurir'
                                                      : 'Tagih Tunai: ${formatRupiah(task['totalAmount'] as int? ?? 0)}',
                                          style: AppTextTheme.caption.copyWith(
                                            color:
                                                task['paymentStatus'] == 'Lunas'
                                                ? AppColors.success
                                                : AppColors.textPrimary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => _openCourierTaskVerification(task),
                                    borderRadius: AppRadius.pillRadius,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryLight,
                                        borderRadius: AppRadius.pillRadius,
                                        border: Border.all(
                                          color: AppColors.primary,
                                          width: 0.6,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.fact_check_outlined,
                                            size: 12,
                                            color: AppColors.primaryDark,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Cek Data',
                                            style: AppTextTheme.caption.copyWith(
                                              color: AppColors.primaryDark,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (task['cashDepositSubmitted'] == true) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: AppColors.warningLight,
                                        borderRadius: AppRadius.pillRadius,
                                        border: Border.all(color: AppColors.warning, width: 0.5),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.hourglass_top_rounded, size: 12, color: AppColors.warning),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Setoran Tunai Dikirim ke Kasir Outlet',
                                            style: AppTextTheme.caption.copyWith(
                                              color: AppColors.textPrimary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (task['type'] == 'Jemput' && !isCompleted) ...[
                                const SizedBox(height: AppSpacing.xs),
                                InkWell(
                                  onTap: () => _showCourierWeightModal(
                                    _ensureTaskInList(task),
                                  ),
                                  borderRadius: AppRadius.cardRadius,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: task['isWeightConfirmed'] == true
                                          ? AppColors.successLight
                                          : const Color(0xFFFEF3C7),
                                      borderRadius: AppRadius.cardRadius,
                                      border: Border.all(
                                        color: task['isWeightConfirmed'] == true
                                            ? AppColors.success.withValues(alpha: 0.5)
                                            : Colors.amber.shade700,
                                        width: 0.8,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          task['isWeightConfirmed'] == true
                                              ? Icons.verified_rounded
                                              : Icons.scale_rounded,
                                          size: 14,
                                          color: task['isWeightConfirmed'] == true
                                              ? AppColors.success
                                              : Colors.brown.shade800,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            task['isWeightConfirmed'] == true
                                                ? 'Berat Di-ACC Kurir: ${task['weightKg']} kg'
                                                : 'Bobot Belum Ditimbang: Menunggu Kurir ACC Berat',
                                            style: AppTextTheme.caption.copyWith(
                                              color: task['isWeightConfirmed'] == true
                                                  ? AppColors.success
                                                  : Colors.brown.shade900,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: task['isWeightConfirmed'] == true
                                                ? AppColors.success
                                                : AppColors.primary,
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            task['isWeightConfirmed'] == true
                                                ? '⚖️ Ubah Timbangan (${task['weightKg']} kg)'
                                                : '⚖️ Timbang & ACC Berat Cucian',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              if (!isCompleted) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFF22C55E),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            'Siaran Lokasi GPS: Aktif',
                                            style: AppTextTheme.caption.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.primaryDark,
                                            ),
                                          ),
                                          const Spacer(),
                                          Text(
                                            task['gpsCheckpoint'] as String? ?? '850m lagi',
                                            style: AppTextTheme.caption.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.textSecondary,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          _buildCheckpointChip(
                                            index: _ensureTaskInList(task),
                                            label: '🛵 Mulai Jalan',
                                            checkpoint: 'Dalam perjalanan (1.5 km)',
                                          ),
                                          _buildCheckpointChip(
                                            index: _ensureTaskInList(task),
                                            label: '📍 Dekat (850m)',
                                            checkpoint: 'Mendekat (850m lagi)',
                                          ),
                                          _buildCheckpointChip(
                                            index: _ensureTaskInList(task),
                                            label: '🏠 Tiba di Depan',
                                            checkpoint: 'Tiba di depan gerbang',
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.md),
                              Row(
                                children: [
                                  Expanded(
                                    child: AppButton.outline(
                                      text: 'Hubungi',
                                      icon: Icons.phone_outlined,
                                      onPressed: () =>
                                          _showContactCustomerModal(task),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: AppButton.outline(
                                      text: 'Peta',
                                      icon: Icons.map_outlined,
                                      onPressed: () {
                                        _launchOrCopy(
                                          context,
                                          'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(task['address'] as String? ?? '')}',
                                          task['address'] as String? ?? '',
                                          'Alamat penjemputan disalin!',
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(
                                    child: AppButton.primary(
                                      text: isCompleted ? 'Selesai' : 'Update',
                                      isDisabled: isCompleted,
                                      icon: Icons.check_circle_outline_rounded,
                                      onPressed: () => _completeTask(
                                        _ensureTaskInList(task),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckpointChip({
    required int index,
    required String label,
    required String checkpoint,
  }) {
    final task = _tasks[index];
    final isCurrent = task['gpsCheckpoint'] == checkpoint;

    return ActionChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
          color: isCurrent ? Colors.white : AppColors.textPrimary,
        ),
      ),
      backgroundColor: isCurrent ? AppColors.primary : AppColors.surface,
      side: BorderSide(color: isCurrent ? AppColors.primary : AppColors.border),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      onPressed: () {
        setState(() {
          _tasks[index]['gpsCheckpoint'] = checkpoint;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Posisi GPS kurir "$checkpoint" berhasil disiarkan ke Pelanggan dan Admin Kasir!',
            ),
            backgroundColor: AppColors.primaryDark,
            duration: const Duration(seconds: 2),
          ),
        );
      },
    );
  }

  Widget _buildFilterChip(int index, String label) {
    final isSelected = _selectedFilter == index;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = index),
      borderRadius: AppRadius.pillRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: AppRadius.pillRadius,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextTheme.captionMedium.copyWith(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Future<void> _launchOrCopy(
    BuildContext context,
    String url,
    String copyText,
    String successNotice,
  ) async {
    try {
      final uri = Uri.parse(url);
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        await Clipboard.setData(ClipboardData(text: copyText));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$successNotice (Tersalin ke clipboard)'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: copyText));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$successNotice (Tersalin ke clipboard)'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    }
  }

  void _showInAppChatCustomer(Map<String, dynamic> task) {
    final customerName = task['customerName'] as String? ?? 'Pelanggan';
    final taskType = task['type'] as String? ?? 'Penjemputan';
    final address = task['address'] as String? ?? '-';
    final taskId = task['id'] as String? ?? 'TSK';

    InAppChatSheet.show(
      context: context,
      title: 'Pelanggan: $customerName',
      subtitle: '$taskType • $address',
      orderId: '#$taskId',
      avatarIcon: Icons.person_rounded,
      avatarColor: AppColors.primary,
      initialMessage:
          'Halo kak $customerName! Saya Bambang, kurir Expres Laundry. Saat ini saya ditugaskan untuk $taskType cucian ke alamat $address.',
      quickReplies: const [
        'Saya sudah tiba di depan rumah kak 🛵',
        'Mohon bantu buka gerbang / pagar ya kak 🚪',
        'Apakah ada orang di rumah saat ini? 🏠',
        'Pakaian sudah berhasil saya serahkan/jemput, terima kasih! 🙏',
      ],
      autoReplyGenerator: (msg) {
        final lower = msg.toLowerCase();
        if (lower.contains('depan') || lower.contains('tiba') || lower.contains('buka') || lower.contains('pagar')) {
          return 'Baik mas Bambang, sebentar ya saya langsung keluar membukakan pagar!';
        } else if (lower.contains('rumah')) {
          return 'Iya mas, ada orang di rumah. Silakan panggil atau ketuk pintu ya!';
        } else if (lower.contains('terima kasih') || lower.contains('selesai')) {
          return 'Sama-sama mas Bambang, terima kasih banyak sudah dibantu dengan rapi dan ramah!';
        } else {
          return 'Siap mas Bambang, pesan sudah saya terima!';
        }
      },
    );
  }

  void _showContactCustomerModal(Map<String, dynamic> task) {
    final customerName = task['customerName'] as String? ?? 'Pelanggan';
    final rawPhone = task['phone'] as String? ?? '081234567890';
    final cleanPhone = rawPhone.replaceAll(RegExp(r'\D'), '');
    final waPhone = cleanPhone.startsWith('0')
        ? '62${cleanPhone.substring(1)}'
        : cleanPhone;
    final taskType = task['type'] as String? ?? 'Penjemputan';
    final address = task['address'] as String? ?? '-';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(bottomSheetContext).size.height * 0.85,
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

                // Customer Header
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.primaryLight,
                      child: Text(
                        customerName.isNotEmpty
                            ? customerName[0].toUpperCase()
                            : 'C',
                        style: AppTextTheme.h2.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(customerName, style: AppTextTheme.h2),
                          const SizedBox(height: 2),
                          Text(
                            rawPhone,
                            style: AppTextTheme.caption.copyWith(
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: taskType.toLowerCase() == 'jemput'
                            ? AppColors.primaryLight
                            : AppColors.accentLight,
                        borderRadius: AppRadius.pillRadius,
                      ),
                      child: Text(
                        taskType.toUpperCase(),
                        style: AppTextTheme.caption.copyWith(
                          color: taskType.toLowerCase() == 'jemput'
                              ? AppColors.primaryDark
                              : AppColors.accentDark,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.md),

                // Address info
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: AppRadius.cardRadius,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 20,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(address, style: AppTextTheme.captionMedium),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                Text(
                  'Pilihan Kontak Pelanggan',
                  style: AppTextTheme.captionMedium.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),

                // In-App Direct Chat Option (Recommended)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withValues(alpha: 0.5),
                    borderRadius: AppRadius.cardRadius,
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: AppRadius.cardRadius,
                        ),
                        child: const Icon(
                          Icons.forum_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Live Chat di Aplikasi',
                              style: AppTextTheme.captionMedium.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Chat langsung pelanggan tanpa WhatsApp',
                              style: AppTextTheme.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.chat_bubble_rounded, size: 14),
                        label: const Text('Buka Chat'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          Navigator.of(bottomSheetContext).pop();
                          _showInAppChatCustomer(task);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),

                // WhatsApp Option
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.cardRadius,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF25D366)
                              .withValues(alpha: 0.15),
                          borderRadius: AppRadius.cardRadius,
                        ),
                        child: const Icon(
                          Icons.chat_rounded,
                          color: Color(0xFF25D366),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'WhatsApp Pelanggan',
                              style: AppTextTheme.captionMedium.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              'Kirim pesan otomatis status kurir',
                              style: AppTextTheme.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.send_rounded, size: 14),
                        label: const Text('Chat WA'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          final msg = Uri.encodeComponent(
                            'Halo $customerName, saya kurir Expres Laundry sedang menuju lokasi untuk $taskType cucian ($address). Mohon pastikan ada di tempat ya!',
                          );
                          _launchOrCopy(
                            context,
                            'https://wa.me/$waPhone?text=$msg',
                            rawPhone,
                            'Nomor WhatsApp pelanggan disalin!',
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.xs),

                // Telepon Option
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.cardRadius,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: AppRadius.cardRadius,
                        ),
                        child: const Icon(
                          Icons.phone_in_talk_rounded,
                          color: AppColors.primaryDark,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Panggilan Suara / Telepon',
                              style: AppTextTheme.captionMedium.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              rawPhone,
                              style: AppTextTheme.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      OutlinedButton.icon(
                        icon: const Icon(Icons.call_rounded, size: 14),
                        label: const Text('Panggil'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryDark,
                          side: const BorderSide(color: AppColors.primary),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          _launchOrCopy(
                            context,
                            'tel:$rawPhone',
                            rawPhone,
                            'Nomor telepon pelanggan disalin!',
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                AppButton.outline(
                  text: 'Tutup',
                  onPressed: () => Navigator.of(bottomSheetContext).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
