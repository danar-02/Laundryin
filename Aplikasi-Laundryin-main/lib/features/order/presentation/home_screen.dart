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
import '../../../core/widgets/active_order_card.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_search_bar.dart';
import '../../../core/widgets/courier_tip_selector.dart';
import '../../../core/widgets/in_app_chat_sheet.dart';
import '../../../core/widgets/laundry_bottom_nav.dart';
import '../../../core/widgets/live_courier_tracking_sheet.dart';
import '../../../core/widgets/location_selector.dart';
import '../../../core/widgets/notification_bell.dart';
import '../../../core/widgets/order_detail_verification_sheet.dart';
import '../../../core/widgets/promo_banner.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/service_card.dart';
import '../../../core/widgets/stage_progress.dart';
import '../../../core/widgets/status_chip.dart';
import '../../auth/domain/user_entity.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/order_model.dart';
import 'order_providers.dart';

/// Customer Home screen displaying greetings, location, search, promos, active orders, and service grid.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentNavIndex = 0;
  String _selectedAddressLabel = 'Alamat Jemput';
  String _selectedAddress = 'Jl. Merpati No. 12, Sukajadi';
  bool _hasUnreadNotification = true;
  int _selectedOrderTab = 0; // 0: Aktif, 1: Riwayat

  Future<void> _refreshData() async {
    ref.invalidate(servicesListProvider);
    ref.invalidate(activeOrderProvider);
    ref.invalidate(orderHistoryProvider);
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text(
          'Apakah kamu yakin ingin keluar dari akun Expres Laundry?',
        ),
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

  void _showLocationSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: SafeArea(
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
                    Text('Pilih Alamat Jemput', style: AppTextTheme.h2),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildAddressOption(
                  label: 'Rumah (Utama)',
                  address: 'Jl. Merpati No. 12, Sukajadi',
                  isSelected: _selectedAddress.contains('Merpati'),
                  onTap: () {
                    setState(() {
                      _selectedAddressLabel = 'Rumah';
                      _selectedAddress = 'Jl. Merpati No. 12, Sukajadi';
                    });
                    Navigator.of(ctx).pop();
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildAddressOption(
                  label: 'Kantor',
                  address: 'Gedung Graha Lt. 3, Sudirman',
                  isSelected: _selectedAddress.contains('Sudirman'),
                  onTap: () {
                    setState(() {
                      _selectedAddressLabel = 'Kantor';
                      _selectedAddress = 'Gedung Graha Lt. 3, Sudirman';
                    });
                    Navigator.of(ctx).pop();
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildAddressOption(
                  label: 'Kost',
                  address: 'Jl. Anggrek No. 5, Dago',
                  isSelected: _selectedAddress.contains('Anggrek'),
                  onTap: () {
                    setState(() {
                      _selectedAddressLabel = 'Kost';
                      _selectedAddress = 'Jl. Anggrek No. 5, Dago';
                    });
                    Navigator.of(ctx).pop();
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton.outline(
                  text: 'Tambah Alamat Baru (P0: C-09)',
                  icon: Icons.add_location_alt_outlined,
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Form Tambah Alamat (P0: C-09) siap dikonfigurasi.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressOption({
    required String label,
    required String address,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.cardRadius,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryLight.withValues(alpha: 0.3)
              : AppColors.surface,
          borderRadius: AppRadius.cardRadius,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? AppColors.primaryDark
                          : AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    address,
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
    );
  }

  void _showNotificationSheet() {
    setState(() => _hasUnreadNotification = false);
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: SafeArea(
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
                  Text('Notifikasi Kamu', style: AppTextTheme.h2),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              _buildNotificationItem(
                icon: Icons.local_laundry_service_rounded,
                iconColor: AppColors.primary,
                title: 'Pakaianmu Sedang Dicuci 🧼',
                body: 'Order ORD-202610-001 kini dalam proses pencucian higienis di outlet.',
                time: '15 menit yang lalu',
              ),
              const Divider(height: AppSpacing.md),
              _buildNotificationItem(
                icon: Icons.local_offer_rounded,
                iconColor: AppColors.warning,
                title: 'Diskon Spesial 30% Untukmu! 🎉',
                body: 'Gunakan kode voucher BARU30 untuk potongan harga s.d. Rp20.000.',
                time: '2 jam yang lalu',
              ),
              const Divider(height: AppSpacing.md),
              _buildNotificationItem(
                icon: Icons.delivery_dining_rounded,
                iconColor: AppColors.primaryDark,
                title: 'Kurir Menuju Lokasimu 🛵',
                body: 'Bambang sedang menuju lokasimu (850 meter lagi • Est. 4 menit tiba).',
                time: 'Live (Saat ini)',
                actionLabel: 'Ketuk untuk Lacak Peta 🗺️',
                onTap: () {
                  Navigator.of(ctx).pop();
                  final activeOrder = ref.read(activeOrderProvider).value;
                  if (activeOrder != null) {
                    _showLiveCourierTrackingSheet(activeOrder);
                  }
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton.primary(
                text: 'Tutup Notifikasi',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String body,
    required String time,
    VoidCallback? onTap,
    String? actionLabel,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.cardRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextTheme.captionMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    body,
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        time,
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                      if (actionLabel != null)
                        Text(
                          actionLabel,
                          style: AppTextTheme.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTrackingSheet(OrderModel order) {
    final stage = mapStatusToStage(order.status) ?? 1;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.88,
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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Lacak Pesanan', style: AppTextTheme.h2),
                        Text(
                          'ID: ${order.orderId}',
                          style: AppTextTheme.captionMedium,
                        ),
                      ],
                    ),
                    StatusChip(status: order.status),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                StageProgress(currentStage: stage),
                const SizedBox(height: AppSpacing.xl),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: AppRadius.cardRadius,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      _buildTrackingStep(
                        title: 'Pesanan Diterima',
                        time: '10.00 WIB',
                        isCompleted: true,
                      ),
                      _buildTrackingStep(
                        title: 'Pakaian Dijemput Kurir',
                        time: '10.30 WIB',
                        isCompleted: true,
                      ),
                      _buildTrackingStep(
                        title: 'Proses Pencucian di Outlet',
                        time: '11.15 WIB (Saat ini)',
                        isCompleted: true,
                        isCurrent: true,
                      ),
                      _buildTrackingStep(
                        title: 'Setrika & Quality Control',
                        time: 'Estimasi: 14.00 WIB',
                        isCompleted: false,
                      ),
                      _buildTrackingStep(
                        title: 'Siap Diantar ke Rumah',
                        time: 'Estimasi: Besok, 16.00 WIB',
                        isCompleted: false,
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Courier & Tip Information Card
                Container(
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
                          CircleAvatar(
                            radius: 20,
                            backgroundColor: AppColors.primaryLight,
                            child: const Icon(
                              Icons.delivery_dining_rounded,
                              color: AppColors.primaryDark,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Kurir: Bambang Sutrisno',
                                  style: AppTextTheme.bodyMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Honda Vario • B 1234 XYZ',
                                  style: AppTextTheme.caption.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton.icon(
                            icon: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 14,
                            ),
                            label: const Text(
                              'Chat Kurir',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primaryDark,
                              side: const BorderSide(color: AppColors.primary),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              _showInAppChatCourier(order);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Divider(height: 1),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.volunteer_activism_rounded,
                                size: 18,
                                color: AppColors.primaryDark,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                order.tipCourier > 0
                                    ? 'Tip Kurir: ${formatRupiah(order.tipCourier)}'
                                    : 'Belum memberi tip',
                                style: AppTextTheme.captionMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: order.tipCourier > 0
                                      ? AppColors.primaryDark
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.favorite_rounded, size: 16),
                            label: Text(
                              order.tipCourier > 0 ? 'Ubah Tip' : 'Beri Tip 🛵',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primaryDark,
                            ),
                            onPressed: () {
                              Navigator.of(ctx).pop();
                              _showCourierTipModal(order);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      // Live Courier Tracking Callout inside tracking sheet
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.cardRadius,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF22C55E)
                                    .withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.radar_rounded,
                                size: 16,
                                color: Color(0xFF22C55E),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Posisi Kurir: Jl. Tebet Barat (850m)',
                                    style: AppTextTheme.caption.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Estimasi tiba 4 menit lagi • 32 km/jam',
                                    style: AppTextTheme.caption.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.map_rounded, size: 14),
                              label: const Text(
                                'Lacak Peta',
                                style: TextStyle(fontSize: 11),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                _showLiveCourierTrackingSheet(order);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Pickup Location Card
                const SizedBox(height: AppSpacing.md),
                Container(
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 18,
                                color: AppColors.error,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                order.orderMethod == 'Antar Sendiri'
                                    ? 'Lokasi Penyerahan di Outlet'
                                    : 'Lokasi Jemput Pakaian',
                                style: AppTextTheme.captionMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: AppRadius.pillRadius,
                            ),
                            child: Text(
                              order.orderMethod,
                              style: AppTextTheme.caption.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Divider(height: 1),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        order.pickupAddress,
                        style: AppTextTheme.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (order.pickupNotes != null &&
                          order.pickupNotes!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.note_alt_outlined,
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Catatan Patokan: "${order.pickupNotes}"',
                                style: AppTextTheme.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton.icon(
                            icon: const Icon(Icons.copy_rounded, size: 14),
                            label: const Text(
                              'Salin Alamat',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.textSecondary,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: order.pickupAddress),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Alamat penjemputan berhasil disalin!',
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          ElevatedButton.icon(
                            icon: const Icon(Icons.map_rounded, size: 14),
                            label: const Text(
                              'Buka di Maps',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () {
                              _launchOrCopy(
                                context,
                                'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(order.pickupAddress)}',
                                order.pickupAddress,
                                'Alamat disalin ke clipboard!',
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      // Live Courier Tracking Callout inside tracking sheet
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.cardRadius,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFF22C55E)
                                    .withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.radar_rounded,
                                size: 16,
                                color: Color(0xFF22C55E),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Posisi Kurir: Jl. Tebet Barat (850m)',
                                    style: AppTextTheme.caption.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Estimasi tiba 4 menit lagi • 32 km/jam',
                                    style: AppTextTheme.caption.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.map_rounded, size: 14),
                              label: const Text(
                                'Lacak Peta',
                                style: TextStyle(fontSize: 11),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              onPressed: () {
                                Navigator.of(ctx).pop();
                                _showLiveCourierTrackingSheet(order);
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Payment Information Card
                const SizedBox(height: AppSpacing.md),
                Container(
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                order.isPaid
                                    ? Icons.check_circle_rounded
                                    : Icons.payments_rounded,
                                size: 18,
                                color: order.isPaid
                                    ? AppColors.success
                                    : AppColors.warning,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Status Pembayaran',
                                style: AppTextTheme.captionMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: order.isPaid
                                  ? AppColors.successLight
                                  : AppColors.warningLight,
                              borderRadius: AppRadius.pillRadius,
                            ),
                            child: Text(
                              order.isAwaitingCourierWeight
                                  ? 'Menunggu Timbangan Kurir'
                                  : order.isPaid
                                  ? 'Lunas (${order.paymentMethod})'
                                  : 'Belum Lunas (${order.paymentMethod})',
                              style: AppTextTheme.caption.copyWith(
                                color: order.isPaid
                                    ? AppColors.success
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      const Divider(height: 1),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Paket Layanan', style: AppTextTheme.caption),
                          Flexible(
                            child: Text(
                              order.treatmentOption,
                              textAlign: TextAlign.right,
                              style: AppTextTheme.captionMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Pewangi', style: AppTextTheme.caption),
                          Text(
                            order.fragrance,
                            style: AppTextTheme.captionMedium.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Biaya Cucian', style: AppTextTheme.caption),
                          Text(
                            order.isAwaitingCourierWeight
                                ? 'Menunggu Timbangan Kurir'
                                : formatRupiah(
                                    order.finalPrice ?? order.estimatedPrice,
                                  ),
                            style: AppTextTheme.captionMedium.copyWith(
                              fontWeight: order.isAwaitingCourierWeight
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: order.isAwaitingCourierWeight
                                  ? AppColors.primaryDark
                                  : null,
                            ),
                          ),
                        ],
                      ),
                      if (order.discountAmount > 0) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              order.promoCode != null
                                  ? 'Diskon Promo (${order.promoCode})'
                                  : 'Diskon Promo',
                              style: AppTextTheme.caption.copyWith(
                                color: AppColors.success,
                              ),
                            ),
                            Text(
                              '-${formatRupiah(order.discountAmount)}',
                              style: AppTextTheme.captionMedium.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (order.tipCourier > 0) ...[
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Tip Kurir 🛵',
                              style: AppTextTheme.caption.copyWith(
                                color: AppColors.primaryDark,
                              ),
                            ),
                            Text(
                              '+${formatRupiah(order.tipCourier)}',
                              style: AppTextTheme.captionMedium.copyWith(
                                color: AppColors.primaryDark,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const Divider(height: AppSpacing.md),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Tagihan',
                            style: AppTextTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            order.isAwaitingCourierWeight
                                ? 'Menunggu Timbangan Kurir'
                                : formatRupiah(order.grandTotal),
                            style: order.isAwaitingCourierWeight
                                ? AppTextTheme.captionMedium.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.bold,
                                  )
                                : AppTextTheme.h3.copyWith(
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.bold,
                                  ),
                          ),
                        ],
                      ),
                      if (order.isAwaitingCourierWeight) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: AppRadius.cardRadius,
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.scale_rounded,
                                size: 16,
                                color: AppColors.primaryDark,
                              ),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(
                                child: Text(
                                  'Pakaian akan ditimbang kurir saat penjemputan. Total biaya pasti diterbitkan setelah kurir melakukan konfirmasi / ACC timbangan.',
                                  style: AppTextTheme.caption.copyWith(
                                    color: AppColors.primaryDark,
                                    fontSize: 11,
                                    height: 1.3,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (order.courierConfirmedWeight != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.successLight,
                            borderRadius: AppRadius.pillRadius,
                            border: Border.all(
                              color: AppColors.success.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 12,
                                color: AppColors.success,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Berat di-ACC Kurir: ${order.courierConfirmedWeight} kg',
                                style: AppTextTheme.caption.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (!order.isPaid) ...[
                        const SizedBox(height: AppSpacing.md),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                            label: Text(
                              order.isAwaitingCourierWeight
                                  ? 'Bayar Setelah Ditimbang Kurir'
                                  : 'Bayar Sekarang (QRIS Instan)',
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: order.isAwaitingCourierWeight
                                  ? AppColors.textMuted
                                  : AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            onPressed: order.isAwaitingCourierWeight
                                ? () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Menunggu kurir tiba dan menimbang cucian untuk menerbitkan tagihan resmi.',
                                        ),
                                        backgroundColor: AppColors.primaryDark,
                                      ),
                                    );
                                  }
                                : () {
                                    Navigator.of(ctx).pop();
                                    _showTrackingPaymentModal(order);
                                  },
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: AppButton.outline(
                    text: 'Cek Data & Rincian Orderan',
                    icon: Icons.fact_check_outlined,
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      OrderDetailVerificationSheet.showFromOrderModel(
                        context,
                        order,
                        viewerRole: 'Customer',
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: AppButton.outline(
                        text: 'Hubungi Outlet',
                        icon: Icons.chat_bubble_outline_rounded,
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          _showContactOutletModal(order);
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton.primary(
                        text: 'Tutup Lacak',
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ),
                  ],
                ),
              ],
            ),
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

  void _showInAppChatOutlet(OrderModel order) {
    InAppChatSheet.show(
      context: context,
      title: 'CS Outlet Expres Laundry Pusat',
      subtitle: 'Admin Dimas • Respon 1-2 menit',
      orderId: '#${order.orderId}',
      avatarIcon: Icons.storefront_rounded,
      avatarColor: AppColors.primary,
      initialMessage:
          'Halo kak! CS Expres Laundry Outlet Pusat di sini. Ada yang bisa kami bantu terkait pesanan #${order.orderId} (${order.serviceName})?',
      quickReplies: const [
        'Kapan cucian saya siap diantar? ⏱️',
        'Pewangi pakaian jangan menyengat ya 🧼',
        'Tolong pisahkan pakaian sutra / luntur 👗',
        'Mohon konfirmasi jika sudah selesai di outlet 🙏',
      ],
      autoReplyGenerator: (msg) {
        final lower = msg.toLowerCase();
        if (lower.contains('siap') ||
            lower.contains('kapan') ||
            lower.contains('antar')) {
          return 'Pesanan #${order.orderId} saat ini sedang proses penyetrikaan & QC kak. Dijadwalkan siap diantar besok pukul 16.00 WIB ya!';
        } else if (lower.contains('pewangi') || lower.contains('parfum')) {
          return 'Siap kak, catatan aroma lembut & segar sudah kami teruskan ke tim cuci operasional!';
        } else if (lower.contains('pisah') ||
            lower.contains('luntur') ||
            lower.contains('sutra')) {
          return 'Baik kak, pakaian sutra/khusus akan dicuci terpisah dengan detergen khusus agar serat kain terjaga.';
        } else {
          return 'Terima kasih atas pesannya kak! Pesan kakak sudah kami konfirmasikan ke supervisor outlet. Ada hal lain yang bisa kami bantu?';
        }
      },
    );
  }

  void _showInAppChatCourier(OrderModel order) {
    InAppChatSheet.show(
      context: context,
      title: 'Kurir: Bambang Sutrisno',
      subtitle: 'Honda Vario • B 1234 XYZ • Online',
      orderId: '#${order.orderId}',
      avatarIcon: Icons.delivery_dining_rounded,
      avatarColor: AppColors.primaryDark,
      initialMessage:
          'Halo kak! Saya Bambang, kurir Expres Laundry yang bertugas untuk pesanan #${order.orderId}. Ada yang ingin disampaikan terkait penjemputan/pengantaran?',
      quickReplies: const [
        'Berapa menit lagi sampai? 🛵',
        'Saya di rumah kak, silakan datang 🏠',
        'Titip di pos satpam saja ya 👮',
        'Tolong hubungi jika sudah di depan pagar',
      ],
      autoReplyGenerator: (msg) {
        final lower = msg.toLowerCase();
        if (lower.contains('menit') ||
            lower.contains('sampai') ||
            lower.contains('kapan')) {
          return 'Halo kak! Saat ini saya sedang meluncur ke lokasi kakak, estimasi tiba sekitar 10-15 menit lagi ya. Mohon ditunggu!';
        } else if (lower.contains('satpam') || lower.contains('titip')) {
          return 'Siap kak! Jika kakak sedang tidak di tempat, pakaian akan saya titipkan ke pos satpam lengkap dengan foto tanda terima.';
        } else if (lower.contains('rumah')) {
          return 'Baik kak, terima kasih! Begitu sampai di depan gerbang akan langsung saya kabari lewat chat ini.';
        } else {
          return 'Siap kak! Pesan kakak sudah saya terima. Saya pastikan cucian #${order.orderId} aman dan sampai tepat waktu.';
        }
      },
    );
  }

  void _showLiveCourierTrackingSheet(OrderModel order) {
    LiveCourierTrackingSheet.show(
      context: context,
      data: CourierTrackingData(
        courierName: 'Bambang Sutrisno',
        courierPhone: '0813-8899-7711',
        vehiclePlate: 'Honda Vario • B 1234 XYZ',
        orderId: '#${order.orderId}',
        customerName: 'Barup',
        customerAddress: order.pickupAddress,
        currentPositionAddress: 'Jl. Tebet Barat Dalam No. 14',
        distanceRemainingMeters: 850,
        etaMinutes: 4,
        speedKmH: 32,
      ),
      onChatCourier: () => _showInAppChatCourier(order),
    );
  }

  void _showContactOutletModal(OrderModel order) {
    final messageController = TextEditingController();
    String? selectedQuickTemplate;
    final quickTemplates = [
      'Kapan cucian saya siap diantar? ⏱️',
      'Pewangi pakaian jangan terlalu menyengat ya 🧼',
      'Tolong pisahkan pakaian luntur / sutra 👗',
      'Mohon kurir hubungi saya sebelum tiba 🛵',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => StatefulBuilder(
        builder: (sheetContext, setModalState) => Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.90,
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

                  // Header Outlet Info
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: AppRadius.cardRadius,
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          color: AppColors.primaryDark,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Expres Laundry Outlet Pusat',
                                    style: AppTextTheme.h2,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.successLight,
                                    borderRadius: AppRadius.pillRadius,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: const BoxDecoration(
                                          color: AppColors.success,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Buka',
                                        style: AppTextTheme.caption.copyWith(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Jl. Tebet Raya No. 42 • Buka 07.00 - 21.00 WIB',
                              style: AppTextTheme.caption.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),

                  // Order reference pill
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: AppRadius.cardRadius,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.receipt_long_rounded,
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            'Order #${order.orderId} • ${order.serviceName}',
                            style: AppTextTheme.captionMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: AppRadius.pillRadius,
                          ),
                          child: Text(
                            order.status.name.toUpperCase(),
                            style: AppTextTheme.caption.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  Text(
                    'Hubungi Langsung Outlet',
                    style: AppTextTheme.captionMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  // 0. Live Chat di Aplikasi (Direct In-App Chat)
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
                                'Chat langsung tanpa WhatsApp (Respon 1-2 menit)',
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
                            Navigator.of(sheetContext).pop();
                            _showInAppChatOutlet(order);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),

                  // 1. WhatsApp Button Card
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
                                'WhatsApp Outlet',
                                style: AppTextTheme.captionMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '+62 812-9876-5432 (Respon cepat)',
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
                            final waMessage = Uri.encodeComponent(
                              'Halo Expres Laundry Outlet, saya ingin menanyakan pesanan #${order.orderId} (${order.serviceName}). Mohon info estimasi selesai dan status terbarunya. Terima kasih!',
                            );
                            _launchOrCopy(
                              context,
                              'https://wa.me/6281298765432?text=$waMessage',
                              '081298765432',
                              'Nomor WhatsApp Outlet disalin!',
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xs),

                  // 2. Telepon Button Card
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
                                'Telepon Langsung',
                                style: AppTextTheme.captionMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '(021) 8370-1234 / 0812-9876-5432',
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
                              'tel:081298765432',
                              '081298765432',
                              'Nomor Telepon Outlet disalin!',
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AppSpacing.lg),

                  // 3. In-App Message / Chat Form
                  Text(
                    'Kirim Pesan Cepat ke Tim Outlet',
                    style: AppTextTheme.captionMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Pilih pesan cepat atau tulis catatan penanganan cucianmu:',
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: quickTemplates.map((t) {
                      final isSelected = selectedQuickTemplate == t;
                      return ChoiceChip(
                        label: Text(
                          t,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surfaceVariant,
                        onSelected: (val) {
                          setModalState(() {
                            selectedQuickTemplate = val ? t : null;
                            if (val) {
                              messageController.text = t;
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    controller: messageController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText:
                          'Tulis pesan atau instruksi khusus untuk outlet...',
                      hintStyle: AppTextTheme.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.cardRadius,
                      ),
                      contentPadding: const EdgeInsets.all(12),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton.primary(
                    text: 'Kirim Pesan ke Outlet',
                    icon: Icons.send_rounded,
                    onPressed: () {
                      final text = messageController.text.trim();
                      if (text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Silakan tulis atau pilih pesan terlebih dahulu.',
                            ),
                            backgroundColor: AppColors.warning,
                          ),
                        );
                        return;
                      }

                      Navigator.of(sheetContext).pop();
                      _showQuickMessageSentDialog(order, text);
                    },
                  ),

                  const SizedBox(height: AppSpacing.md),
                  const Divider(),
                  const SizedBox(height: AppSpacing.xs),

                  // 4. Kurir Shortcut
                  Row(
                    children: [
                      const CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primaryLight,
                        child: Icon(
                          Icons.two_wheeler_rounded,
                          size: 18,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kurir Pesanan: Bambang Sutrisno',
                              style: AppTextTheme.captionMedium.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '0813-8899-7711 • Honda Vario',
                              style: AppTextTheme.caption.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        icon: const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 14,
                        ),
                        label: const Text('Hubungi Kurir'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primaryDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(sheetContext).pop();
                          _showInAppChatCourier(order);
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: AppSpacing.md),
                  AppButton.outline(
                    text: 'Kembali ke Lacak Pesanan',
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      _showTrackingSheet(order);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showQuickMessageSentDialog(OrderModel order, String userMessage) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.success),
            const SizedBox(width: AppSpacing.xs),
            Expanded(child: Text('Pesan Terkirim!', style: AppTextTheme.h2)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pesanmu mengenai pesanan #${order.orderId} telah diteruskan ke Supervisor Outlet Expres Laundry:',
              style: AppTextTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: AppRadius.cardRadius,
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                '"$userMessage"',
                style: AppTextTheme.captionMedium.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: AppRadius.cardRadius,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.support_agent_rounded,
                    color: AppColors.primaryDark,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'Respon Outlet: "Halo! Catatanmu sudah kami terima dan instruksi langsung diteruskan ke tim pencucian. Cucianmu diproses dengan aman & teliti."',
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              _showTrackingSheet(order);
            },
            child: const Text('Kembali ke Lacak Pesanan'),
          ),
        ],
      ),
    );
  }

  void _showTrackingPaymentModal(OrderModel order) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.qr_code_2_rounded, color: AppColors.primary),
            const SizedBox(width: AppSpacing.xs),
            Text('Bayar Pesanan via QRIS', style: AppTextTheme.h2),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Scan QRIS untuk melunasi tagihan pesanan ${order.orderId}',
              style: AppTextTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: AppRadius.cardRadius,
                border: Border.all(color: AppColors.border, width: 2),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.qr_code_rounded,
                    size: 120,
                    color: AppColors.textPrimary,
                  ),
                  Text(
                    'QRIS EXPRES LAUNDRY',
                    style: AppTextTheme.caption.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Pembayaran:', style: AppTextTheme.body),
                Text(
                  formatRupiah(order.grandTotal),
                  style: AppTextTheme.h3.copyWith(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.of(dialogCtx).pop();
              await ref
                  .read(orderRepositoryProvider)
                  .updateOrderPayment(
                    order.orderId,
                    method: 'QRIS',
                    status: 'Lunas',
                  );
              ref.invalidate(activeOrderProvider);
              ref.invalidate(orderHistoryProvider);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Pembayaran via QRIS berhasil dikonfirmasi (Lunas)!',
                    ),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Konfirmasi Pembayaran Lunas'),
          ),
        ],
      ),
    );
  }

  void _showCourierTipModal(OrderModel order) {
    int tipAmount = order.tipCourier > 0 ? order.tipCourier : 5000;
    String? selectedNote = 'Terima kasih banyak! 🙏';

    final notes = [
      'Terima kasih banyak! 🙏',
      'Cepat dan rapi! ⚡',
      'Hati-hati di jalan! 🛵',
      'Mantap pelayanannya! ⭐',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (_, setModalState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.88,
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
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.primaryLight,
                          child: const Icon(
                            Icons.delivery_dining_rounded,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Beri Tip Kurir', style: AppTextTheme.h2),
                              Text(
                                'Apresiasi untuk Bambang Sutrisno (Order ${order.orderId})',
                                style: AppTextTheme.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    CourierTipSelector(
                      selectedTip: tipAmount,
                      onTipChanged: (val) {
                        setModalState(() => tipAmount = val);
                      },
                    ),

                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Pesan Penyemangat (Opsional)',
                      style: AppTextTheme.captionMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: notes.map((note) {
                        final isSel = selectedNote == note;
                        return ChoiceChip(
                          label: Text(note, style: AppTextTheme.caption),
                          selected: isSel,
                          selectedColor: AppColors.primaryLight,
                          backgroundColor: AppColors.surface,
                          side: BorderSide(
                            color: isSel ? AppColors.primary : AppColors.border,
                          ),
                          onSelected: (_) {
                            setModalState(() => selectedNote = note);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    AppButton.primary(
                      text: tipAmount > 0
                          ? 'Kirim Tip ${formatRupiah(tipAmount)}'
                          : 'Simpan Pilihan',
                      onPressed: () async {
                        Navigator.of(ctx).pop();
                        await ref
                            .read(orderRepositoryProvider)
                            .updateCourierTip(order.orderId, tipAmount);
                        ref.invalidate(activeOrderProvider);
                        ref.invalidate(orderHistoryProvider);

                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                tipAmount > 0
                                    ? 'Tip sebesar ${formatRupiah(tipAmount)} berhasil dikirim ke kurir Bambang! 🎉'
                                    : 'Pengaturan tip kurir diperbarui.',
                              ),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrackingStep({
    required String title,
    required String time,
    required bool isCompleted,
    bool isCurrent = false,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Icon(
              isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: isCurrent
                  ? AppColors.primary
                  : (isCompleted ? AppColors.success : AppColors.textMuted),
              size: 20,
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 24,
                color: isCompleted ? AppColors.success : AppColors.border,
              ),
          ],
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppTextTheme.captionMedium.copyWith(
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                      color: isCurrent
                          ? AppColors.primaryDark
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                Text(
                  time,
                  style: AppTextTheme.caption.copyWith(
                    color: isCurrent
                        ? AppColors.primary
                        : AppColors.textSecondary,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showPromoSheet(PromoBannerItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: SafeArea(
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
              Text(item.title, style: AppTextTheme.h2),
              const SizedBox(height: AppSpacing.xs),
              Text(
                item.subtitle,
                style: AppTextTheme.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (item.code != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight.withValues(alpha: 0.3),
                    borderRadius: AppRadius.cardRadius,
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Kode Voucher:', style: AppTextTheme.caption),
                          Text(
                            item.code!,
                            style: AppTextTheme.h2.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.copy_rounded,
                          color: AppColors.primary,
                        ),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: item.code!));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Kode voucher "${item.code}" berhasil disalin!',
                              ),
                              backgroundColor: AppColors.success,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              AppButton.primary(
                text: 'Gunakan Promo Ini',
                onPressed: () {
                  Navigator.of(ctx).pop();
                  if (item.code != null) {
                    Clipboard.setData(ClipboardData(text: item.code!));
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Voucher promo aktif! Salin kode "${item.code}" saat memesan.',
                      ),
                      backgroundColor: AppColors.primaryDark,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(bottom: false, child: _buildBody()),
      bottomNavigationBar: LaundryBottomNav(
        currentIndex: _currentNavIndex,
        onTap: (idx) {
          setState(() => _currentNavIndex = idx);
        },
        customItems: const [
          LaundryBottomNavItem(
            label: 'Beranda',
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
          ),
          LaundryBottomNavItem(
            label: 'Pesanan',
            icon: Icons.receipt_long_outlined,
            activeIcon: Icons.receipt_long_rounded,
            badgeCount: 1,
          ),
          LaundryBottomNavItem(
            label: 'Promo',
            icon: Icons.local_offer_outlined,
            activeIcon: Icons.local_offer_rounded,
          ),
          LaundryBottomNavItem(
            label: 'Profil',
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentNavIndex) {
      case 1:
        return _buildOrdersTab();
      case 2:
        return _buildPromosTab();
      case 3:
        return _buildProfileTab();
      case 0:
      default:
        return _buildHomeTab();
    }
  }

  // TAB 0: BERANDA
  Widget _buildHomeTab() {
    final filteredServicesAsync = ref.watch(filteredServicesProvider);
    final activeOrderAsync = ref.watch(activeOrderProvider);

    return RefreshIndicator(
      onRefresh: _refreshData,
      color: AppColors.primary,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // 1. Header (Location Selector & Notification Bell)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: LocationSelector.selected(
                      label: _selectedAddressLabel,
                      address: _selectedAddress,
                      onTap: _showLocationSheet,
                    ),
                  ),
                  NotificationBell(
                    hasUnread: _hasUnreadNotification,
                    onTap: _showNotificationSheet,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton(
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.textSecondary,
                    ),
                    tooltip: 'Keluar dari Akun',
                    onPressed: _showLogoutDialog,
                  ),
                ],
              ),
            ),
          ),

          // 2. Greeting & Search Bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'Hai, ',
                        style: AppTextTheme.h2.copyWith(
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Text(
                        'Barup! 👋',
                        style: AppTextTheme.h2.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Mau cuci apa hari ini?',
                    style: AppTextTheme.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppSearchBar(
                    hintText: 'Cari layanan cuci, sepatu, karpet...',
                    onChanged: (val) {
                      ref
                          .read(serviceSearchQueryProvider.notifier)
                          .setQuery(val);
                    },
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ),

          // 3. Promo Banner Carousel
          SliverToBoxAdapter(
            child: PromoBanner(
              items: [
                PromoBannerItem(
                  title: 'Diskon Pengguna Baru 30%',
                  subtitle:
                      'Hemat sampai Rp20.000 untuk pesanan cucian pertamamu!',
                  badgeText: 'PENGGUNA BARU',
                  code: 'BARU30',
                  onTap: () => _showPromoSheet(
                    const PromoBannerItem(
                      title: 'Diskon Pengguna Baru 30%',
                      subtitle: 'Hemat sampai Rp20.000 untuk pesanan cucian pertamamu!',
                      code: 'BARU30',
                    ),
                  ),
                ),
                PromoBannerItem(
                  title: 'Gratis Ongkir Jemput Antar',
                  subtitle: 'Antar jemput tanpa biaya untuk cucian kiloan minimum 5 kg.',
                  badgeText: 'HEMAT ONGKIR',
                  code: 'FREEONGKIR',
                  onTap: () => _showPromoSheet(
                    const PromoBannerItem(
                      title: 'Gratis Ongkir Jemput Antar',
                      subtitle: 'Antar jemput tanpa biaya untuk cucian kiloan minimum 5 kg.',
                      code: 'FREEONGKIR',
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),

          // 4. Active Order Section (if available)
          SliverToBoxAdapter(
            child: activeOrderAsync.when(
              data: (activeOrder) {
                if (activeOrder == null) return const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Pesanan Aktif'),
                    ActiveOrderCard(
                      orderId: activeOrder.orderId,
                      serviceName: activeOrder.serviceName,
                      status: activeOrder.status,
                      scheduleText: activeOrder.tipCourier > 0
                          ? '${activeOrder.scheduleText} • Pewangi: ${activeOrder.fragrance} • Tip: ${formatRupiah(activeOrder.tipCourier)} • [${activeOrder.paymentStatus}]'
                          : '${activeOrder.scheduleText} • Pewangi: ${activeOrder.fragrance} • [${activeOrder.paymentStatus}]',
                      onTap: () => _showTrackingSheet(activeOrder),
                    ),
                    // Real-Time Courier Movement Alert Notification Card
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        AppSpacing.sm,
                        AppSpacing.screenPadding,
                        0,
                      ),
                      child: InkWell(
                        onTap: () => _showLiveCourierTrackingSheet(activeOrder),
                        borderRadius: AppRadius.cardRadius,
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: AppRadius.cardRadius,
                            border: Border.all(color: const Color(0xFF0284C7)),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0284C7)
                                    .withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFF0284C7)
                                          .withValues(alpha: 0.15),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.two_wheeler_rounded,
                                    color: Color(0xFF0284C7),
                                    size: 22,
                                  ),
                                ],
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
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
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            'Kurir Sedang Bergerak Menuju Lokasimu',
                                            style: AppTextTheme.captionMedium
                                                .copyWith(
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.textPrimary,
                                                ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Bambang: Jl. Tebet Barat (850m • Est. 4 mnt tiba)',
                                      style: AppTextTheme.caption.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 11,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              ElevatedButton.icon(
                                icon: const Icon(
                                  Icons.navigation_rounded,
                                  size: 14,
                                ),
                                label: const Text(
                                  'Lacak',
                                  style: TextStyle(fontSize: 12),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0284C7),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () =>
                                    _showLiveCourierTrackingSheet(activeOrder),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                );
              },
              loading: () => const Column(
                children: [
                  SectionHeader(title: 'Pesanan Aktif'),
                  ActiveOrderCard.loading(),
                  SizedBox(height: AppSpacing.lg),
                ],
              ),
              error: (_, _) => const SizedBox.shrink(),
            ),
          ),

          // 5. Section Header "Layanan Kami"
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Layanan Kami',
              subtitle: 'Pilih layanan sesuai kebutuhan pakaianmu',
              actionText: 'Lihat Semua',
              onActionTap: () {
                ref.read(serviceSearchQueryProvider.notifier).setQuery('');
              },
            ),
          ),

          // 6. Service Grid 3x2
          filteredServicesAsync.when(
            data: (services) {
              if (services.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 48,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Layanan tidak ditemukan',
                            style: AppTextTheme.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                  vertical: AppSpacing.sm,
                ),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    childAspectRatio: 1.15,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final service = services[index];
                    return ServiceCard(
                      title: service.name,
                      startingPrice: service.startingPrice,
                      unit: service.unit,
                      icon: service.icon,
                      colorTheme: service.colorTheme,
                      badge: service.badge,
                      isInactive: !service.isActive,
                      onTap: () {
                        context.push('/service-detail/${service.id}');
                      },
                    );
                  }, childCount: services.length),
                ),
              );
            },
            loading: () => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                ),
                child: Container(
                  height: 240,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            error: (error, _) => SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 48,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('Gagal memuat layanan', style: AppTextTheme.h3),
                      const SizedBox(height: AppSpacing.md),
                      AppButton.outline(
                        text: 'Coba Lagi',
                        onPressed: () => ref.invalidate(servicesListProvider),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Bottom padding for scroll view to clear bottom nav
          const SliverToBoxAdapter(
            child: SizedBox(height: AppSpacing.bottomNavHeight + AppSpacing.xl),
          ),
        ],
      ),
    );
  }

  // TAB 1: PESANAN
  Widget _buildOrdersTab() {
    final historyAsync = ref.watch(orderHistoryProvider);
    final activeFallback = ref.watch(activeOrderProvider).value;
    final allOrders = historyAsync.asData?.value ?? [?activeFallback];

    final activeOrders = allOrders
        .where((o) => o.status != OrderStatus.selesai)
        .toList();
    final completedOrders = allOrders
        .where((o) => o.status == OrderStatus.selesai)
        .toList();

    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pesanan Saya', style: AppTextTheme.h1),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Pantau cucian aktif dan cek riwayat pesanan serta data lengkapmu',
              style: AppTextTheme.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Segmented Tabs
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedOrderTab = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedOrderTab == 0
                            ? AppColors.primary
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _selectedOrderTab == 0
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Pesanan Aktif (${activeOrders.length})',
                          style: AppTextTheme.captionMedium.copyWith(
                            color: _selectedOrderTab == 0
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedOrderTab = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: _selectedOrderTab == 1
                            ? AppColors.primary
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _selectedOrderTab == 1
                              ? AppColors.primary
                              : AppColors.border,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Riwayat Pesanan (${completedOrders.length})',
                          style: AppTextTheme.captionMedium.copyWith(
                            color: _selectedOrderTab == 1
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            if (_selectedOrderTab == 0) ...[
              if (activeOrders.isEmpty)
                _buildEmptyOrdersState(
                  'Belum ada pesanan aktif saat ini.',
                  'Pilih layanan di Beranda untuk membuat pesanan baru.',
                )
              else
                ...activeOrders.map(
                  (order) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _buildCustomerOrderCard(order, isCompleted: false),
                  ),
                ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight.withValues(alpha: 0.4),
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      color: AppColors.primaryDark,
                      size: 18,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Menampilkan ${completedOrders.length} riwayat pesanan selesai. Tekan "Cek Data" untuk verifikasi detail cucian, pewangi & pembayaran.',
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.primaryDark,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (completedOrders.isEmpty)
                _buildEmptyOrdersState(
                  'Belum ada riwayat pesanan selesai.',
                  'Pesanan yang telah selesai akan tercatat otomatis di sini.',
                )
              else
                ...completedOrders.map(
                  (order) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _buildCustomerOrderCard(order, isCompleted: true),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyOrdersState(String title, String subtitle) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 40,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(title, style: AppTextTheme.h3, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerOrderCard(
    OrderModel order, {
    required bool isCompleted,
  }) {
    final stage = mapStatusToStage(order.status) ?? 2;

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
              Text(
                order.orderId,
                style: AppTextTheme.captionMedium.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              StatusChip(status: order.status),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(order.serviceName, style: AppTextTheme.h3),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            order.isAwaitingCourierWeight
                ? '${order.scheduleText} • Menunggu Timbangan Kurir'
                : '${order.scheduleText} • Total: ${formatRupiah(order.grandTotal)}',
            style: AppTextTheme.caption.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Paket: ${order.treatmentOption} • Pewangi: ${order.fragrance}',
            style: AppTextTheme.caption.copyWith(
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w600,
              fontSize: 11,
            ),
          ),
          Text(
            'Pemesan: ${order.customerName} (${order.customerPhone}) • ${order.pickupAddress}',
            style: AppTextTheme.caption.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),

          // Status, Tip & Promo Badges
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: 4,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: order.isPaid
                      ? AppColors.successLight
                      : AppColors.warningLight,
                  borderRadius: AppRadius.pillRadius,
                  border: Border.all(
                    color: order.isPaid ? AppColors.success : AppColors.warning,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      order.isPaid
                          ? Icons.check_circle_rounded
                          : Icons.payments_rounded,
                      size: 14,
                      color: order.isPaid
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      order.isPaid
                          ? 'Lunas (${order.paymentMethod})'
                          : 'Belum Lunas (${order.paymentMethod})',
                      style: AppTextTheme.caption.copyWith(
                        color: order.isPaid
                            ? AppColors.success
                            : AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: order.tipCourier > 0
                      ? AppColors.primaryLight
                      : AppColors.surfaceVariant,
                  borderRadius: AppRadius.pillRadius,
                  border: Border.all(
                    color: order.tipCourier > 0
                        ? AppColors.primary
                        : AppColors.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.volunteer_activism_rounded,
                      size: 14,
                      color: order.tipCourier > 0
                          ? AppColors.primaryDark
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      order.tipCourier > 0
                          ? 'Tip: ${formatRupiah(order.tipCourier)}'
                          : 'Tip: Rp0',
                      style: AppTextTheme.caption.copyWith(
                        color: order.tipCourier > 0
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              if (order.promoCode != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: AppRadius.pillRadius,
                    border: Border.all(color: AppColors.primary),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.local_offer_rounded,
                        size: 14,
                        color: AppColors.primaryDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Promo: ${order.promoCode}',
                        style: AppTextTheme.caption.copyWith(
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

          if (!isCompleted) ...[
            const SizedBox(height: AppSpacing.md),
            StageProgress(currentStage: stage),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton.outline(
                    text: 'Lacak Status',
                    icon: Icons.location_searching_rounded,
                    onPressed: () => _showTrackingSheet(order),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppButton.outline(
                    text: 'Cek Data',
                    icon: Icons.fact_check_outlined,
                    onPressed: () =>
                        OrderDetailVerificationSheet.showFromOrderModel(
                          context,
                          order,
                          viewerRole: 'Customer',
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: AppButton.outline(
                    text: 'Peta Kurir 🗺️',
                    icon: Icons.navigation_rounded,
                    onPressed: () => _showLiveCourierTrackingSheet(order),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                AppButton.outline(
                  text: order.tipCourier > 0 ? 'Tip' : 'Tip 🛵',
                  icon: Icons.favorite_border_rounded,
                  isFullWidth: false,
                  onPressed: () => _showCourierTipModal(order),
                ),
              ],
            ),
          ] else ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton.outline(
                    text: 'Cek Data',
                    icon: Icons.fact_check_outlined,
                    onPressed: () =>
                        OrderDetailVerificationSheet.showFromOrderModel(
                          context,
                          order,
                          viewerRole: 'Customer',
                        ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: AppButton.outline(
                    text: 'Pesan Lagi',
                    icon: Icons.replay_rounded,
                    onPressed: () =>
                        context.push('/service-detail/${order.serviceId}'),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                AppButton.outline(
                  text: 'Tip 🛵',
                  icon: Icons.favorite_border_rounded,
                  isFullWidth: false,
                  onPressed: () => _showCourierTipModal(order),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // TAB 2: PROMO
  Widget _buildPromosTab() {
    final promosAsync = ref.watch(promosListProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Promo & Voucher', style: AppTextTheme.h1),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Gunakan kode voucher untuk cucian hemat setiap hari',
            style: AppTextTheme.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),

          promosAsync.when(
            data: (promos) {
              if (promos.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Text(
                      'Belum ada promo aktif saat ini.',
                      style: AppTextTheme.body,
                    ),
                  ),
                );
              }
              return Column(
                children: promos.map((promo) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: _buildVoucherCard(
                      title: promo.title,
                      description: promo.description,
                      code: promo.code,
                      expiry: promo.expiryText,
                      badgeText: promo.badgeText,
                    ),
                  );
                }).toList(),
              );
            },
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (_, _) => Column(
              children: [
                _buildVoucherCard(
                  title: 'Diskon Pengguna Baru 30%',
                  description:
                      'Potongan hingga Rp20.000 tanpa minimal transaksi.',
                  code: 'BARU30',
                  expiry: 'Berlaku s.d. 31 Des 2026',
                  badgeText: 'Diskon 30%',
                ),
                const SizedBox(height: AppSpacing.md),
                _buildVoucherCard(
                  title: 'Gratis Ongkir Jemput Antar',
                  description: 'Bebas biaya pengantaran untuk layanan cuci kiloan min. 5 kg.',
                  code: 'FREEONGKIR',
                  expiry: 'Berlaku setiap hari',
                  badgeText: 'Gratis Ongkir',
                ),
                const SizedBox(height: AppSpacing.md),
                _buildVoucherCard(
                  title: 'Diskon Express 20%',
                  description:
                      'Khusus pesanan Express Kilat selesai dalam 6-12 jam.',
                  code: 'KILATHEMAT',
                  expiry: 'Berlaku s.d. Minggu ini',
                  badgeText: 'Express 20%',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoucherCard({
    required String title,
    required String description,
    required String code,
    required String expiry,
    String? badgeText,
  }) {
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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.local_offer_rounded,
                  color: AppColors.primaryDark,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(title, style: AppTextTheme.h3)),
                        if (badgeText != null) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              borderRadius: AppRadius.pillRadius,
                            ),
                            child: Text(
                              badgeText,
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
                    Text(
                      expiry,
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
          const SizedBox(height: AppSpacing.sm),
          Text(
            description,
            style: AppTextTheme.body.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  code,
                  style: AppTextTheme.captionMedium.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Row(
                children: [
                  AppButton.outline(
                    text: 'Gunakan',
                    isFullWidth: false,
                    icon: Icons.check_circle_outline_rounded,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: code));
                      setState(() => _currentNavIndex = 0);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Voucher "$code" disalin! Pilih layanan favoritmu.',
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AppButton.primary(
                    text: 'Salin Kode',
                    isFullWidth: false,
                    icon: Icons.copy_rounded,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: code));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Kode voucher "$code" berhasil disalin!',
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // TAB 3: PROFIL
  Widget _buildProfileTab() {
    final user = ref.watch(authStateProvider).user;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profil Saya', style: AppTextTheme.h1),
          const SizedBox(height: AppSpacing.lg),

          // User Info Card
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.cardRadius,
              border: Border.all(color: AppColors.border),
              boxShadow: AppShadows.card,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.primaryLight,
                  child: Text(
                    (user?.name.isNotEmpty ?? false)
                        ? user!.name[0].toUpperCase()
                        : 'B',
                    style: AppTextTheme.h1.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'Barup', style: AppTextTheme.h2),
                      const SizedBox(height: 2),
                      Text(
                        user?.phoneNumber ?? '+62 812-3456-7890',
                        style: AppTextTheme.captionMedium,
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: AppRadius.pillRadius,
                        ),
                        child: Text(
                          'Role: ${user?.role.name.toUpperCase() ?? 'CUSTOMER'}',
                          style: AppTextTheme.caption.copyWith(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(title: 'Pengaturan Akun'),

          _buildProfileMenuItem(
            icon: Icons.person_outline_rounded,
            title: 'Lengkapi / Ubah Profil (C-14)',
            subtitle: 'Nama lengkap, email, dan alamat',
            onTap: () => context.push('/complete-profile'),
          ),
          _buildProfileMenuItem(
            icon: Icons.location_on_outlined,
            title: 'Kelola Alamat Tersimpan',
            subtitle: _selectedAddress,
            onTap: _showLocationSheet,
          ),

          const SizedBox(height: AppSpacing.xl),
          const SectionHeader(title: 'Pengujian Lintas Role (Milestone 3)'),

          _buildProfileMenuItem(
            icon: Icons.delivery_dining_rounded,
            title: 'Masuk Portal Kurir',
            subtitle: 'Beralih peran ke kurir jemput-antar',
            onTap: () async {
              await ref
                  .read(authStateProvider.notifier)
                  .switchRole(UserRole.courier);
              if (mounted) context.go('/courier');
            },
          ),
          _buildProfileMenuItem(
            icon: Icons.point_of_sale_rounded,
            title: 'Masuk Portal Kasir',
            subtitle: 'Beralih peran ke kasir timbangan & proses',
            onTap: () async {
              await ref
                  .read(authStateProvider.notifier)
                  .switchRole(UserRole.cashier);
              if (mounted) context.go('/cashier');
            },
          ),

          const SizedBox(height: AppSpacing.xl),

          // Logout Button
          AppButton.outline(
            text: 'Keluar dari Akun',
            icon: Icons.logout_rounded,
            onPressed: _showLogoutDialog,
          ),
          const SizedBox(height: AppSpacing.xxl),
        ],
      ),
    );
  }

  Widget _buildProfileMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primaryDark, size: 22),
      ),
      title: Text(
        title,
        style: AppTextTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextTheme.caption.copyWith(color: AppColors.textSecondary),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textMuted,
      ),
      onTap: onTap,
    );
  }
}
