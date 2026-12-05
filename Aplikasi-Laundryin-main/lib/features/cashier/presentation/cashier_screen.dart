import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_shadows.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_theme.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/live_courier_tracking_sheet.dart';
import '../../../core/widgets/order_detail_verification_sheet.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/domain/user_entity.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../order/domain/order_model.dart';
import '../../order/presentation/order_providers.dart';

/// Screen for Cashier portal (S-01 to S-06).
class CashierScreen extends ConsumerStatefulWidget {
  const CashierScreen({super.key});

  @override
  ConsumerState<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends ConsumerState<CashierScreen> {
  int _selectedFilter = 0; // 0: Semua, 1: Ditimbang, 2: Dicuci, 3: Siap Diantar, 4: Riwayat

  final List<Map<String, dynamic>> _orders = [
    {
      'id': 'ORD-202610-001',
      'customer': 'Barup',
      'phone': '081234567890',
      'address': 'Jl. Merpati No. 12, Sukajadi',
      'notes': 'Pagar abu-abu, bel rumah di pagar depan',
      'orderMethod': 'Jemput Kurir',
      'service': 'Cuci Kiloan',
      'treatmentOption': 'Cuci + Setrika + Rapikan',
      'fragrance': 'Snappy & Philux',
      'unit': 'kg',
      'unitPrice': 7000,
      'weight': 4.0,
      'total': 28000,
      'tip': 5000,
      'status': OrderStatus.dicuci,
      'courier': 'Bambang (Kurir 1)',
      'isPaid': false,
      'paymentMethod': 'Tunai',
      'courierCashDeposit': {
        'courierName': 'Bambang (Kurir 1)',
        'orderAmount': 28000,
        'tipAmount': 5000,
        'totalCash': 33000,
        'note': 'Uang tunai pas Rp33.000 sudah diterima fisik dari pelanggan di lokasi.',
        'time': 'Hari ini, 10.45 WIB',
        'isVerifiedByCashier': false,
        'status': 'Menunggu Konfirmasi Kasir',
      },
    },
    {
      'id': 'ORD-202610-002',
      'customer': 'Dewi Lestari',
      'phone': '081322334455',
      'address': 'Jl. Anggrek No. 15, Sukajadi',
      'notes': 'Pagar hitam, samping warung kelontong',
      'orderMethod': 'Jemput Kurir',
      'service': 'Cuci Kiloan',
      'treatmentOption': 'Cuci + Rapikan (Tanpa Setrika)',
      'fragrance': 'Akasia & Sakura',
      'unit': 'kg',
      'unitPrice': 5000,
      'weight': null,
      'total': null,
      'tip': 0,
      'status': OrderStatus.dijemput,
      'courier': 'Bambang (Kurir 1)',
      'isPaid': false,
      'paymentMethod': 'Tunai',
    },
    {
      'id': 'ORD-202610-003',
      'customer': 'Ahmad Fauzi',
      'phone': '081987654321',
      'address': 'Gedung Graha Lt. 3, Sudirman',
      'notes': 'Titip di resepsionis lobby utama',
      'orderMethod': 'Jemput Kurir',
      'service': 'Cuci Satuan',
      'treatmentOption': 'Cuci + Setrika + Rapikan',
      'fragrance': 'Downy (Red/Mystique)',
      'unit': 'item',
      'unitPrice': 15000,
      'weight': 2.0,
      'total': 30000,
      'tip': 10000,
      'status': OrderStatus.siapDiantar,
      'courier': 'Belum ditugaskan',
      'isPaid': true,
      'paymentMethod': 'Transfer Bank',
      'transferProof': {
        'bankName': 'BCA (Bank Central Asia)',
        'accountNumber': '8801 2345 6789 003',
        'accountHolder': 'Expres Laundry Official',
        'senderName': 'AHMAD FAUZI',
        'amount': 40000,
        'referenceNumber': 'TRX-BCA-98234123',
        'transferDate': '28 Nov 2026, 11.20 WIB',
        'status': 'Terverifikasi Otomatis (Lunas)',
        'channel': 'BCA Mobile Banking',
      },
    },
  ];

  void _showWeighingDialog(int index) {
    final order = _orders[index];
    final weightController = TextEditingController(
      text: order['weight'] != null ? '${order['weight']}' : '3.5',
    );

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final parsedWeight = double.tryParse(weightController.text) ?? 0.0;
          final calcTotal = (parsedWeight * (order['unitPrice'] as int)).round();

          return AlertDialog(
            title: Text('Input Timbangan', style: AppTextTheme.h2),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Order: ${order['id']} (${order['customer']})',
                  style: AppTextTheme.bodyMedium.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.md),
                Text('Berat Riil (${order['unit']}):', style: AppTextTheme.captionMedium),
                const SizedBox(height: AppSpacing.xs),
                TextField(
                  controller: weightController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    suffixText: order['unit'] as String,
                    border: OutlineInputBorder(borderRadius: AppRadius.inputRadius),
                  ),
                  onChanged: (_) => setDialogState(() {}),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Akhir:', style: AppTextTheme.body),
                    Text(
                      formatRupiah(calcTotal),
                      style: AppTextTheme.h3.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  setState(() {
                    _orders[index]['weight'] = parsedWeight;
                    _orders[index]['total'] = calcTotal;
                    _orders[index]['status'] = OrderStatus.ditimbang;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Timbangan berhasil disimpan: $parsedWeight ${order['unit']} (${formatRupiah(calcTotal)})'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _updateStatus(int index) {
    final order = _orders[index];
    OrderStatus nextStatus;
    final current = order['status'] as OrderStatus;
    if (current == OrderStatus.dijemput ||
        current == OrderStatus.kurirMenujuLokasi ||
        current == OrderStatus.ditimbang) {
      nextStatus = OrderStatus.dicuci;
    } else if (current == OrderStatus.dicuci) {
      nextStatus = OrderStatus.disetrika;
    } else if (current == OrderStatus.disetrika) {
      nextStatus = OrderStatus.siapDiantar;
    } else if (current == OrderStatus.siapDiantar) {
      nextStatus = OrderStatus.dalamPengantaran;
    } else {
      nextStatus = OrderStatus.selesai;
    }

    setState(() {
      _orders[index]['status'] = nextStatus;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Status order ${order['id']} diubah ke: ${nextStatus.name}'),
        backgroundColor: AppColors.primaryDark,
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun Kasir?'),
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

  void _assignCourier(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tugaskan Kurir', style: AppTextTheme.h2),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delivery_dining_rounded, color: AppColors.primary),
              title: const Text('Bambang (Kurir 1)'),
              subtitle: const Text('Sedang di zona Sukajadi'),
              onTap: () {
                Navigator.of(ctx).pop();
                setState(() {
                  _orders[index]['courier'] = 'Bambang (Kurir 1)';
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kurir Bambang berhasil ditugaskan!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delivery_dining_rounded, color: AppColors.primary),
              title: const Text('Agus (Kurir 2)'),
              subtitle: const Text('Sedang di zona Pasteur'),
              onTap: () {
                Navigator.of(ctx).pop();
                setState(() {
                  _orders[index]['courier'] = 'Agus (Kurir 2)';
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Kurir Agus berhasil ditugaskan!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentDetails(int index) {
    final order = _orders[index];
    final totalLayanan = order['total'] as int? ?? 0;
    final tipKurir = (order['tip'] as int?) ?? 0;
    final totalTagihan = totalLayanan + tipKurir;
    final method = order['paymentMethod'] ?? 'QRIS';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success),
            const SizedBox(width: AppSpacing.xs),
            Text('Detail Pembayaran', style: AppTextTheme.h2),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Order: ${order['id']} (${order['customer']})', style: AppTextTheme.captionMedium),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: AppRadius.cardRadius,
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded, color: AppColors.success, size: 20),
                  const SizedBox(width: AppSpacing.xs),
                  Text('STATUS: LUNAS ($method)', style: AppTextTheme.captionMedium.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Biaya Cucian:', style: TextStyle(color: AppColors.textSecondary)),
                Text(formatRupiah(totalLayanan), style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            if (tipKurir > 0) ...[
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Tip Kurir 🛵:', style: TextStyle(color: AppColors.primaryDark)),
                  Text(formatRupiah(tipKurir), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
                ],
              ),
            ],
            const Divider(height: AppSpacing.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Total Pembayaran:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(formatRupiah(totalTagihan), style: AppTextTheme.h3.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.print_rounded, size: 16),
            label: const Text('Cetak Struk'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Struk kasir berhasil dicetak!'), backgroundColor: AppColors.success),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextTheme.caption.copyWith(color: AppColors.textSecondary)),
          Flexible(
            child: Text(
              value,
              style: AppTextTheme.captionMedium.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showTransferProofDialog(int index) {
    final order = _orders[index];
    final proof = order['transferProof'] as Map<String, dynamic>?;
    final total = proof?['amount'] as int? ?? order['total'] as int? ?? 0;
    final refNo = proof?['referenceNumber'] as String? ?? 'TRX-BCA-98234123';
    final sender = proof?['senderName'] as String? ?? (order['customer'] as String).toUpperCase();
    final bank = proof?['bankName'] as String? ?? 'BCA (Bank Central Asia)';
    final accNo = proof?['accountNumber'] as String? ?? '8801 2345 6789 003';
    final date = proof?['transferDate'] as String? ?? '28 Nov 2026, 11.20 WIB';
    final status = proof?['status'] as String? ?? 'Terverifikasi Otomatis (Lunas)';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
        content: Container(
          width: 380,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.cardRadius,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Bank Header Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: const BoxDecoration(
                  color: Color(0xFF003D79), // BCA Blue
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.account_balance_rounded, color: Colors.white, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  bank,
                                  style: AppTextTheme.bodyMedium.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: AppRadius.pillRadius,
                          ),
                          child: const Text(
                            'BUKTI TRANSFER',
                            style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.check_circle_rounded, color: Color(0xFF00897B), size: 32),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'TRANSFER BERHASIL',
                      style: AppTextTheme.captionMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                    Text(
                      formatRupiah(total),
                      style: AppTextTheme.h2.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              // Slip Details
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    _buildReceiptRow('No. Referensi', refNo),
                    _buildReceiptRow('Waktu Transfer', date),
                    _buildReceiptRow('Pengirim', sender),
                    _buildReceiptRow('Rekening Tujuan', accNo),
                    _buildReceiptRow('Penerima', 'Expres Laundry Official'),
                    _buildReceiptRow('ID Pesanan', order['id'] as String),
                    const Divider(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.successLight,
                        borderRadius: AppRadius.cardRadius,
                        border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_rounded, color: AppColors.success, size: 16),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Status: $status',
                              style: AppTextTheme.caption.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Action buttons
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.print_rounded, size: 16),
                        label: const Text('Cetak Bukti'),
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Bukti transfer berhasil dicetak!'),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: const Text('Tutup'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCourierCashDepositDialog(int index) {
    final order = _orders[index];
    final deposit = order['courierCashDeposit'] as Map<String, dynamic>?;
    if (deposit == null) return;

    final courierName = deposit['courierName'] as String? ?? 'Kurir';
    final totalCash = deposit['totalCash'] as int? ?? 0;
    final orderAmount = deposit['orderAmount'] as int? ?? (order['total'] as int? ?? 0);
    final tipAmount = deposit['tipAmount'] as int? ?? (order['tip'] as int? ?? 0);
    final note = deposit['note'] as String? ?? '-';
    final time = deposit['time'] as String? ?? 'Hari ini';

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.price_check_rounded, color: AppColors.warning),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: Text(
                'Konfirmasi Setoran Kurir',
                style: AppTextTheme.h2,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Periksa fisik uang tunai yang diserahkan oleh $courierName untuk pesanan ${order['id']}:',
              style: AppTextTheme.body,
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: AppRadius.cardRadius,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  _buildReceiptRow('Nama Kurir', courierName),
                  _buildReceiptRow('Pelanggan', order['customer'] as String),
                  _buildReceiptRow('Waktu Setor', time),
                  _buildReceiptRow('Catatan Kurir', note),
                  const Divider(height: AppSpacing.sm),
                  _buildReceiptRow('Biaya Cucian', formatRupiah(orderAmount)),
                  if (tipAmount > 0)
                    _buildReceiptRow('Tip Kurir', '+${formatRupiah(tipAmount)}'),
                  const Divider(height: AppSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Uang Tunai:',
                        style: AppTextTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        formatRupiah(totalCash),
                        style: AppTextTheme.h3.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: AppColors.warningLight,
                borderRadius: AppRadius.cardRadius,
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded, size: 16, color: AppColors.warning),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Pastikan uang fisik telah diterima kasir di counter sebelum konfirmasi.',
                      style: AppTextTheme.caption.copyWith(color: AppColors.textPrimary, fontSize: 11),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.check_circle_rounded, size: 16),
            label: const Text('Konfirmasi Uang Tunai Diterima (Lunas)'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _orders[index]['isPaid'] = true;
                _orders[index]['courierCashDeposit']['isVerifiedByCashier'] = true;
                _orders[index]['courierCashDeposit']['status'] = 'Diterima Kasir (Lunas)';
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Setoran tunai ${formatRupiah(totalCash)} dari $courierName berhasil diverifikasi kasir! Pesanan Lunas.',
                  ),
                  backgroundColor: AppColors.success,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showAdminCourierTrackingDialog(int index) {
    final order = _orders[index];
    final courier = order['courier'] as String? ?? 'Bambang (Kurir 1)';
    LiveCourierTrackingSheet.show(
      context: context,
      data: CourierTrackingData(
        courierName: courier,
        courierPhone: '0813-8899-7711',
        vehiclePlate: 'Honda Vario • B 1234 XYZ',
        orderId: order['id'] as String,
        customerName: order['customer'] as String,
        customerAddress: 'Jl. Merpati No. 12, Sukajadi',
        currentPositionAddress: 'Jl. Tebet Barat Dalam No. 14',
        distanceRemainingMeters: 850,
        etaMinutes: 4,
        speedKmH: 32,
        statusDescription: 'Kurir sedang dalam perjalanan ke lokasi customer',
      ),
    );
  }

  void _recordCashPayment(int index) {
    final order = _orders[index];
    if (order['isPaid'] == true) {
      _showPaymentDetails(index);
      return;
    }

    final totalLayanan = order['total'] as int? ?? 0;
    final tipKurir = (order['tip'] as int?) ?? 0;
    final totalTagihan = totalLayanan + tipKurir;
    String selectedMethod = 'Tunai';

    final paymentMethods = [
      {'id': 'Tunai', 'label': '💵 Tunai'},
      {'id': 'QRIS', 'label': '📱 QRIS'},
      {'id': 'Transfer Bank', 'label': '🏦 Transfer'},
      {'id': 'Kartu Debit', 'label': '💳 EDC / Debit'},
    ];

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text('Catat Pembayaran Tunai', style: AppTextTheme.h2),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Konfirmasi penerimaan pembayaran dari customer ${order['customer']}:',
                    style: AppTextTheme.body,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Metode Penerimaan (Tunai & Non-Tunai):', style: AppTextTheme.captionMedium.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: paymentMethods.map((m) {
                      final isSelected = selectedMethod == m['id'];
                      return ChoiceChip(
                        label: Text(m['label']!),
                        selected: isSelected,
                        selectedColor: AppColors.primaryLight,
                        labelStyle: TextStyle(
                          color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() => selectedMethod = m['id']!);
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Biaya Cucian:', style: TextStyle(color: AppColors.textSecondary)),
                      Text(formatRupiah(totalLayanan), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  if (tipKurir > 0) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Tip Kurir 🛵:', style: TextStyle(color: AppColors.primaryDark)),
                        Text(
                          formatRupiah(tipKurir),
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryDark),
                        ),
                      ],
                    ),
                  ],
                  const Divider(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Diterima:', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        formatRupiah(totalTagihan),
                        style: AppTextTheme.h3.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    selectedMethod == 'Tunai'
                        ? 'Simpan uang di kasir outlet dan berikan struk.'
                        : 'Pastikan notifikasi/struk $selectedMethod telah berhasil diterima.',
                    style: AppTextTheme.caption.copyWith(color: AppColors.textSecondary, fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                onPressed: () {
                  Navigator.of(ctx).pop();
                  setState(() {
                    _orders[index]['isPaid'] = true;
                    _orders[index]['paymentMethod'] = selectedMethod;
                    if (selectedMethod == 'Transfer Bank') {
                      _orders[index]['transferProof'] = {
                        'bankName': 'BCA (Bank Central Asia)',
                        'accountNumber': '8801 2345 6789 001',
                        'accountHolder': 'Expres Laundry Official',
                        'senderName': (order['customer'] as String).toUpperCase(),
                        'amount': totalTagihan,
                        'referenceNumber': 'TRX-BCA-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
                        'transferDate': 'Hari ini, 12.00 WIB',
                        'status': 'Terverifikasi Kasir Outlet',
                        'channel': 'M-Banking / ATM Transfer',
                      };
                    }
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        selectedMethod == 'Tunai'
                            ? 'Pembayaran tunai ${formatRupiah(totalTagihan)} untuk ${order['id']} berhasil dicatat!'
                            : 'Pembayaran $selectedMethod ${formatRupiah(totalTagihan)} untuk ${order['id']} berhasil dicatat!',
                      ),
                      backgroundColor: AppColors.success,
                    ),
                  );
                },
                child: Text(
                  selectedMethod == 'Tunai' ? 'Terima Tunai' : 'Terima $selectedMethod',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Map<String, dynamic> _orderModelToCashierOrder(OrderModel o) {
    return {
      'id': o.orderId,
      'customer': o.customerName,
      'phone': o.customerPhone,
      'address': o.pickupAddress,
      'notes': o.pickupNotes ?? '',
      'orderMethod': o.orderMethod,
      'service': o.serviceName,
      'treatmentOption': o.treatmentOption,
      'fragrance': o.fragrance,
      'unit': o.unit,
      'unitPrice': o.unitPrice ?? 7000,
      'weight': o.courierConfirmedWeight ?? (o.orderMethod != 'Jemput Kurir' ? o.quantity?.toDouble() : null),
      'total': o.isAwaitingCourierWeight ? null : o.grandTotal,
      'tip': o.tipCourier,
      'status': o.status,
      'courier': o.courierName,
      'isPaid': o.isPaid,
      'paymentMethod': o.paymentMethod,
      'promoCode': o.promoCode,
      'discountAmount': o.discountAmount,
      'scheduleText': o.scheduleText,
      'isFromIncomingSync': true,
    };
  }

  int _ensureOrderInList(Map<String, dynamic> order) {
    final idx = _orders.indexWhere((o) => o['id'] == order['id']);
    if (idx != -1) return idx;
    _orders.add(order);
    return _orders.length - 1;
  }

  void _openCashierOrderVerification(Map<String, dynamic> order) {
    OrderDetailVerificationSheet.show(
      context,
      viewerRole: 'Toko',
      orderId: order['id'] as String,
      status: order['status'] as OrderStatus,
      timestampText: order['scheduleText'] as String? ?? 'Order Hari Ini',
      customerName: order['customer'] as String? ?? '-',
      customerPhone: order['phone'] as String? ?? '-',
      orderMethod: order['orderMethod'] as String? ?? 'Jemput Kurir',
      address: order['address'] as String? ?? '-',
      notes: order['notes'] as String?,
      serviceName: order['service'] as String? ?? '-',
      treatmentOption:
          order['treatmentOption'] as String? ?? 'Cuci + Setrika + Rapikan',
      fragrance: order['fragrance'] as String? ?? 'Snappy & Philux',
      weightText: order['weight'] != null
          ? '${order['weight']} ${order['unit'] ?? 'kg'}'
          : 'Menunggu Timbangan Kurir',
      unitPrice: order['unitPrice'] as int?,
      unit: order['unit'] as String? ?? 'kg',
      courierName: order['courier'] as String? ?? 'Belum ditugaskan',
      paymentMethod: order['paymentMethod'] as String? ?? 'Tunai',
      paymentStatus: order['isPaid'] == true ? 'Lunas' : 'Belum Lunas',
      promoCode: order['promoCode'] as String?,
      discountAmount: order['discountAmount'] as int? ?? 0,
      tipAmount: order['tip'] as int? ?? 0,
      subtotalAmount: order['total'] as int?,
      totalAmount: order['total'] as int?,
      isAwaitingWeight: order['weight'] == null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authStateProvider).user;
    final repoHistory =
        ref.watch(orderHistoryProvider).asData?.value ?? const <OrderModel>[];

    final newIncomingOrders = repoHistory
        .where((o) =>
            o.orderId != 'ORD-202610-001' &&
            o.orderId != 'ORD-202610-000' &&
            o.orderId != 'ORD-202610-999' &&
            o.status != OrderStatus.selesai &&
            !_orders.any((local) => local['id'] == o.orderId))
        .map(_orderModelToCashierOrder)
        .toList();

    final allActiveQueue = [
      ..._orders.where((o) => o['status'] != OrderStatus.selesai),
      ...newIncomingOrders,
    ];

    final repoCompletedOrders = repoHistory
        .where((o) =>
            o.status == OrderStatus.selesai &&
            !_orders.any((local) => local['id'] == o.orderId))
        .map(_orderModelToCashierOrder)
        .toList();

    final historyOrders = [
      ..._orders.where((o) => o['status'] == OrderStatus.selesai),
      ...repoCompletedOrders,
    ];

    final timbangCount = allActiveQueue
        .where((o) =>
            o['status'] == OrderStatus.dijemput ||
            o['status'] == OrderStatus.kurirMenujuLokasi ||
            o['status'] == OrderStatus.ditimbang)
        .length;
    final prosesCount = allActiveQueue
        .where((o) =>
            o['status'] == OrderStatus.dicuci ||
            o['status'] == OrderStatus.disetrika)
        .length;
    final siapAntarCount = allActiveQueue
        .where((o) =>
            o['status'] == OrderStatus.siapDiantar ||
            o['status'] == OrderStatus.dalamPengantaran)
        .length;

    final filtered = _selectedFilter == 4
        ? historyOrders
        : allActiveQueue.where((o) {
            if (_selectedFilter == 1) {
              return o['status'] == OrderStatus.dijemput ||
                  o['status'] == OrderStatus.kurirMenujuLokasi ||
                  o['status'] == OrderStatus.ditimbang;
            }
            if (_selectedFilter == 2) {
              return o['status'] == OrderStatus.dicuci ||
                  o['status'] == OrderStatus.disetrika;
            }
            if (_selectedFilter == 3) {
              return o['status'] == OrderStatus.siapDiantar ||
                  o['status'] == OrderStatus.dalamPengantaran;
            }
            return true;
          }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.textPrimary,
        elevation: 0,
        title: Text(
          'Portal Kasir - Outlet Pusat',
          style: AppTextTheme.h3.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz_rounded, color: Colors.white),
            tooltip: 'Ganti Role ke Customer',
            onPressed: () async {
              await ref.read(authStateProvider.notifier).switchRole(UserRole.customer);
              if (context.mounted) context.go('/home');
            },
          ),
          TextButton.icon(
            icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 18),
            label: const Text('Keluar', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            onPressed: _showLogoutDialog,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Cashier Header Banner
            Container(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              decoration: const BoxDecoration(
                color: AppColors.textPrimary,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white.withValues(alpha: 0.15),
                    child: const Icon(Icons.point_of_sale_rounded, size: 30, color: Colors.white),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Kasir Outlet',
                          style: AppTextTheme.h3.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.3),
                                borderRadius: AppRadius.pillRadius,
                              ),
                              child: Text(
                                'Role: Kasir',
                                style: AppTextTheme.caption.copyWith(color: AppColors.warningLight, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '${allActiveQueue.length} order hari ini',
                              style: AppTextTheme.caption.copyWith(color: Colors.white.withValues(alpha: 0.8)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.sm),

            // Live Courier Radar Monitoring Banner for Admin
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.radar_rounded, color: Color(0xFF38BDF8), size: 20),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF22C55E),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Pantau Kurir Lapangan (Live GPS)',
                                style: AppTextTheme.caption.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'Bambang: 850m ke customer • Agus: Standby',
                            style: AppTextTheme.caption.copyWith(
                              color: const Color(0xFF94A3B8),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF38BDF8),
                        side: const BorderSide(color: Color(0xFF38BDF8)),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => _showAdminCourierTrackingDialog(0),
                      child: const Text('Monitor Kurir', style: TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Filter status chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
              child: Row(
                children: [
                  _buildFilterChip(0, 'Semua (${allActiveQueue.length})'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(1, 'Timbang ($timbangCount)'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(2, 'Proses ($prosesCount)'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(3, 'Siap Antar ($siapAntarCount)'),
                  const SizedBox(width: AppSpacing.sm),
                  _buildFilterChip(4, 'Riwayat (${historyOrders.length})'),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // Order Queue List
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        'Tidak ada order pada filter ini.',
                        style: AppTextTheme.body.copyWith(color: AppColors.textSecondary),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenPadding,
                        vertical: AppSpacing.xs,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final order = filtered[index];
                        final isFinished = order['status'] == OrderStatus.selesai;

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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(order['id'] as String, style: AppTextTheme.captionMedium.copyWith(fontWeight: FontWeight.bold)),
                                if (order['isFromIncomingSync'] == true && !isFinished) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryLight,
                                      borderRadius: AppRadius.pillRadius,
                                    ),
                                    child: Text(
                                      'Order Masuk',
                                      style: AppTextTheme.caption.copyWith(
                                        color: AppColors.primaryDark,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            StatusChip(status: order['status'] as OrderStatus),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(order['customer'] as String, style: AppTextTheme.h3),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          '${order['service']} (${order['treatmentOption'] ?? 'Komplit'}) • ${order['weight'] != null ? '${order['weight']} ${order['unit']}' : 'Belum ditimbang'} • Pewangi: ${order['fragrance'] ?? 'Snappy & Philux'}',
                          style: AppTextTheme.body.copyWith(color: AppColors.textSecondary),
                        ),
                        if (order['total'] != null) ...[
                          const SizedBox(height: AppSpacing.xxs),
                          Row(
                            children: [
                              Text(
                                'Total: ${formatRupiah(order['total'] as int)}',
                                style: AppTextTheme.captionMedium.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if ((order['tip'] as int? ?? 0) > 0) ...[
                                const SizedBox(width: AppSpacing.sm),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: AppRadius.pillRadius,
                                    border: Border.all(color: AppColors.primary, width: 0.5),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.volunteer_activism_rounded, size: 10, color: AppColors.primaryDark),
                                      const SizedBox(width: 3),
                                      Text(
                                        'Tip: ${formatRupiah(order['tip'] as int)}',
                                        style: AppTextTheme.caption.copyWith(
                                          color: AppColors.primaryDark,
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
                        ],
                        const SizedBox(height: AppSpacing.xs),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            if (order['weight'] == null) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: Colors.amber.shade700, width: 0.8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.scale_rounded, size: 14, color: Colors.brown),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Menunggu Timbangan Kurir',
                                      style: AppTextTheme.caption.copyWith(
                                        color: Colors.brown.shade800,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            InkWell(
                              onTap: () => _assignCourier(_ensureOrderInList(order)),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceVariant,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.delivery_dining_rounded, size: 14, color: AppColors.primary),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Kurir: ${order['courier']}',
                                      style: AppTextTheme.caption.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (order['courier'] != 'Belum ditugaskan') ...[
                              InkWell(
                                onTap: () => _showAdminCourierTrackingDialog(_ensureOrderInList(order)),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0284C7).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFF0284C7), width: 0.8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.navigation_rounded, size: 14, color: Color(0xFF0284C7)),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Lacak Posisi Kurir',
                                        style: AppTextTheme.caption.copyWith(
                                          color: const Color(0xFF0284C7),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            InkWell(
                              onTap: () => _recordCashPayment(_ensureOrderInList(order)),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: order['isPaid'] == true ? AppColors.successLight : AppColors.warningLight,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      order['isPaid'] == true ? Icons.check_circle_rounded : Icons.payments_rounded,
                                      size: 14,
                                      color: order['isPaid'] == true ? AppColors.success : AppColors.warning,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      order['isPaid'] == true
                                          ? 'Lunas (${order['paymentMethod'] ?? 'QRIS'})'
                                          : 'Bayar Tunai',
                                      style: AppTextTheme.caption.copyWith(
                                        color: order['isPaid'] == true ? AppColors.success : AppColors.textPrimary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            InkWell(
                              onTap: () => _openCashierOrderVerification(order),
                              borderRadius: BorderRadius.circular(6),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryLight,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(color: AppColors.primary, width: 0.8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.fact_check_outlined, size: 14, color: AppColors.primaryDark),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Cek Data',
                                      style: AppTextTheme.caption.copyWith(
                                        color: AppColors.primaryDark,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (order['paymentMethod'] == 'Transfer Bank' || order['transferProof'] != null) ...[
                              InkWell(
                                onTap: () => _showTransferProofDialog(_ensureOrderInList(order)),
                                borderRadius: BorderRadius.circular(6),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF003D79).withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: const Color(0xFF003D79), width: 0.8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.receipt_long_rounded, size: 14, color: Color(0xFF003D79)),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Lihat Bukti Transfer',
                                        style: AppTextTheme.caption.copyWith(
                                          color: const Color(0xFF003D79),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (order['courierCashDeposit'] != null) ...[
                          const SizedBox(height: AppSpacing.sm),
                          if (order['courierCashDeposit']['isVerifiedByCashier'] == true) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.successLight,
                                borderRadius: AppRadius.cardRadius,
                                border: Border.all(color: AppColors.success.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.verified_rounded, size: 16, color: AppColors.success),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Setoran tunai dari ${order['courierCashDeposit']['courierName']} telah diterima Kasir (Lunas)',
                                      style: AppTextTheme.caption.copyWith(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else ...[
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              decoration: BoxDecoration(
                                color: AppColors.warningLight,
                                borderRadius: AppRadius.cardRadius,
                                border: Border.all(color: AppColors.warning),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.announcement_rounded, size: 18, color: AppColors.warning),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          'Konfirmasi Setoran dari ${order['courierCashDeposit']['courierName']}',
                                          style: AppTextTheme.captionMedium.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Kurir telah menerima uang tunai ${formatRupiah(order['courierCashDeposit']['totalCash'] as int)} dari pelanggan. Harap periksa fisik uang tunai & konfirmasi.',
                                    style: AppTextTheme.caption.copyWith(color: AppColors.textSecondary, fontSize: 11),
                                  ),
                                  const SizedBox(height: 6),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton.icon(
                                      icon: const Icon(Icons.rule_rounded, size: 14),
                                      label: const Text('Periksa Setoran Kurir', style: TextStyle(fontSize: 12)),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.warning,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () => _showCourierCashDepositDialog(_ensureOrderInList(order)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton.outline(
                                text: order['weight'] == null ? 'Timbang' : 'Ubah Berat',
                                icon: Icons.scale_rounded,
                                onPressed: () => _showWeighingDialog(_ensureOrderInList(order)),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: AppButton.primary(
                                text: isFinished ? 'Selesai' : 'Update Status',
                                isDisabled: isFinished,
                                icon: Icons.arrow_forward_rounded,
                                onPressed: () => _updateStatus(_ensureOrderInList(order)),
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

  Widget _buildFilterChip(int index, String label) {
    final isSelected = _selectedFilter == index;
    return InkWell(
      onTap: () => setState(() => _selectedFilter = index),
      borderRadius: AppRadius.pillRadius,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.textPrimary : AppColors.surface,
          borderRadius: AppRadius.pillRadius,
          border: Border.all(
            color: isSelected ? AppColors.textPrimary : AppColors.border,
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
}
