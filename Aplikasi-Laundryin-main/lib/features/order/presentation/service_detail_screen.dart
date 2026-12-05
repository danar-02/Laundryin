import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_theme.dart';
import '../../../core/utils/format_rupiah.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/benefit_tile.dart';
import '../../../core/widgets/courier_tip_selector.dart';
import '../../../core/widgets/eyebrow_label.dart';
import '../../../core/widgets/hero_image_header.dart';
import '../../../core/widgets/info_stat_box.dart';
import '../../../core/widgets/note_callout.dart';
import '../../../core/widgets/rating_pill.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../core/widgets/sticky_action_bar.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/order_model.dart';
import '../domain/promo_model.dart';
import '../domain/service_model.dart';
import '../domain/service_options.dart';
import 'order_providers.dart';

/// Screen displaying full details, benefits, pricing, and terms for a selected service.
class ServiceDetailScreen extends ConsumerStatefulWidget {
  final String serviceId;

  const ServiceDetailScreen({super.key, required this.serviceId});

  @override
  ConsumerState<ServiceDetailScreen> createState() =>
      _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends ConsumerState<ServiceDetailScreen> {
  final Set<String> _selectedBenefits = {};
  bool _isBenefitsInitialized = false;
  LaundryTreatmentPackage? _selectedPackage;
  LaundryFragrance? _selectedFragrance;

  @override
  Widget build(BuildContext context) {
    final serviceAsync = ref.watch(serviceDetailProvider(widget.serviceId));
    final promosAsync = ref.watch(promosListProvider);
    final availablePromos = promosAsync.asData?.value ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: serviceAsync.when(
        data: (service) {
          if (service == null) {
            return SafeArea(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.search_off_rounded,
                      size: 54,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text('Layanan tidak ditemukan', style: AppTextTheme.h2),
                    const SizedBox(height: AppSpacing.md),
                    AppButton.outline(
                      text: 'Kembali',
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                  ],
                ),
              ),
            );
          }

          final treatmentPackages = getTreatmentPackagesForService(service.id);
          final fragranceOptions = getFragrancesForService(service.id);

          if (!_isBenefitsInitialized) {
            _selectedBenefits.addAll(service.benefits);
            _selectedPackage = treatmentPackages.first;
            _selectedFragrance = fragranceOptions.first;
            _isBenefitsInitialized = true;
          }

          final activePackage = _selectedPackage ?? treatmentPackages.first;
          final activeFragrance = _selectedFragrance ?? fragranceOptions.first;

          return Stack(
            children: [
              // Scrollable Content
              SingleChildScrollView(
                padding: const EdgeInsets.only(
                  bottom: 120, // Space for bottom StickyActionBar
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Hero Image Header with back button and badge
                    HeroImageHeader(
                      height: 240,
                      imageUrl: service.imageUrl,
                      badgeText: service.badge,
                      placeholderIcon: service.icon,
                      onBackTap: () {
                        if (Navigator.of(context).canPop()) {
                          Navigator.of(context).pop();
                        } else {
                          GoRouter.of(context).go('/home');
                        }
                      },
                    ),

                    // 2. Service Info & Rating
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.screenPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          EyebrowLabel(text: service.categoryLabel),
                          const SizedBox(height: AppSpacing.xs),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  service.name,
                                  style: AppTextTheme.h1,
                                ),
                              ),
                              RatingPill(
                                rating: service.ratingAvg > 0
                                    ? service.ratingAvg
                                    : null,
                                reviewCount: service.ratingCount > 0
                                    ? service.ratingCount
                                    : null,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            service.description,
                            style: AppTextTheme.bodyLarge.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),

                          // 3. Info Stat Box (ETA & Min Order)
                          InfoStatBox(
                            leftLabel: 'Estimasi Pengerjaan',
                            leftValue: service.etaText,
                            leftIcon: Icons.schedule_rounded,
                            rightLabel: 'Minimal Pemesanan',
                            rightValue:
                                '${service.minQty} ${service.unit.toUpperCase()}',
                            rightIcon: Icons.scale_rounded,
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // 4. Section Header "Keunggulan Layanan"
                          SectionHeader(
                            title: 'Keunggulan Layanan',
                            subtitle:
                                'Pilih keunggulan yang kamu inginkan (${_selectedBenefits.length}/${service.benefits.length} aktif)',
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // 5. Grid of 4 Benefit Tiles
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            padding: EdgeInsets.zero,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  mainAxisSpacing: AppSpacing.sm,
                                  crossAxisSpacing: AppSpacing.sm,
                                  childAspectRatio: 1.5,
                                ),
                            itemCount: service.benefits.length,
                            itemBuilder: (context, index) {
                              final benefit = service.benefits[index];
                              final isSelected = _selectedBenefits.contains(
                                benefit,
                              );
                              return BenefitTile(
                                icon: Icons.verified_rounded,
                                label: benefit,
                                isSelected: isSelected,
                                onTap: () {
                                  setState(() {
                                    if (isSelected) {
                                      _selectedBenefits.remove(benefit);
                                    } else {
                                      _selectedBenefits.add(benefit);
                                    }
                                  });
                                },
                              );
                            },
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // 6. Note Callout
                          NoteCallout.info(
                            title: 'Catatan Penting',
                            message: service.note,
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // 7. Paket Pengerjaan & Perbedaan Harga (Setrika / Dirapikan)
                          SectionHeader(
                            title: 'Pilihan Paket & Harga',
                            subtitle:
                                'Harga berbeda sesuai layanan setrika & dirapikan',
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildPackageSelector(
                            packages: treatmentPackages,
                            selected: activePackage,
                            unit: service.unit,
                            onSelect: (pkg) {
                              setState(() => _selectedPackage = pkg);
                            },
                          ),
                          const SizedBox(height: AppSpacing.xl),

                          // 8. Pilihan Bau Pewangi
                          SectionHeader(
                            title: 'Pilihan Bau Pewangi',
                            subtitle:
                                'Pilih aroma pewangi favorit yang kamu suka',
                            padding: EdgeInsets.zero,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildFragranceSelector(
                            fragrances: fragranceOptions,
                            selected: activeFragrance,
                            onSelect: (fragrance) {
                              setState(() => _selectedFragrance = fragrance);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // 9. Sticky Bottom Action Bar
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: StickyActionBar(
                  price: activePackage.pricePerUnit,
                  priceLabel: activePackage.id == treatmentPackages.first.id
                      ? 'Mulai dari'
                      : 'Paket dipilih',
                  customPriceText:
                      '${formatRupiah(activePackage.pricePerUnit)}/${service.unit}',
                  buttonText: 'Pesan Sekarang',
                  buttonIcon: Icons.shopping_bag_outlined,
                  onButtonPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Pesan ${service.name} (Milestone 4: C-03 Form Pesanan)',
                        ),
                        backgroundColor: AppColors.primaryDark,
                      ),
                    );
                    _showOrderSheet(
                      context,
                      service,
                      _selectedBenefits,
                      availablePromos,
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Terjadi kesalahan memuat detail layanan',
                    style: AppTextTheme.h3,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton.outline(
                    text: 'Coba Lagi',
                    onPressed: () =>
                        ref.invalidate(serviceDetailProvider(widget.serviceId)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPackageSelector({
    required List<LaundryTreatmentPackage> packages,
    required LaundryTreatmentPackage selected,
    required String unit,
    required ValueChanged<LaundryTreatmentPackage> onSelect,
  }) {
    return Column(
      children: packages.map((pkg) {
        final isChosen = pkg.id == selected.id;
        return InkWell(
          onTap: () => onSelect(pkg),
          borderRadius: AppRadius.cardRadius,
          child: Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isChosen
                  ? AppColors.primaryLight.withValues(alpha: 0.35)
                  : AppColors.surface,
              borderRadius: AppRadius.cardRadius,
              border: Border.all(
                color: isChosen ? AppColors.primary : AppColors.border,
                width: isChosen ? 1.5 : 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  pkg.icon,
                  color: isChosen
                      ? AppColors.primaryDark
                      : AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pkg.title,
                        style: AppTextTheme.captionMedium.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isChosen
                              ? AppColors.primaryDark
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        pkg.subtitle,
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: [
                          _buildFinishingTag(
                            pkg.hasIroning ? '✓ Setrika' : '✕ Tanpa Setrika',
                            isIncluded: pkg.hasIroning,
                          ),
                          _buildFinishingTag(
                            pkg.hasNeatFolding
                                ? '✓ Dirapikan'
                                : '✕ Tanpa Dirapikan',
                            isIncluded: pkg.hasNeatFolding,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${formatRupiah(pkg.pricePerUnit)} / $unit',
                      style: AppTextTheme.captionMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isChosen
                            ? AppColors.primaryDark
                            : AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Icon(
                      isChosen
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_off_rounded,
                      color: isChosen ? AppColors.primary : AppColors.textMuted,
                      size: 18,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFinishingTag(String label, {required bool isIncluded}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: isIncluded
            ? AppColors.successLight
            : AppColors.surfaceVariant,
        borderRadius: AppRadius.pillRadius,
        border: Border.all(
          color: isIncluded
              ? AppColors.success.withValues(alpha: 0.4)
              : AppColors.border,
          width: 0.5,
        ),
      ),
      child: Text(
        label,
        style: AppTextTheme.caption.copyWith(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: isIncluded ? AppColors.success : AppColors.textSecondary,
        ),
      ),
    );
  }

  Widget _buildFragranceSelector({
    required List<LaundryFragrance> fragrances,
    required LaundryFragrance selected,
    required ValueChanged<LaundryFragrance> onSelect,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: fragrances.map((fragrance) {
            final isChosen = fragrance.id == selected.id;
            return ChoiceChip(
              avatar: Icon(
                fragrance.icon,
                size: 16,
                color: isChosen ? Colors.white : AppColors.primaryDark,
              ),
              label: Text(
                fragrance.name,
                style: AppTextTheme.caption.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isChosen ? Colors.white : AppColors.textPrimary,
                ),
              ),
              selected: isChosen,
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surfaceVariant,
              side: BorderSide(
                color: isChosen ? AppColors.primary : AppColors.border,
              ),
              onSelected: (_) => onSelect(fragrance),
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.xs),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primaryLight.withValues(alpha: 0.3),
            borderRadius: AppRadius.cardRadius,
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Icon(selected.icon, size: 16, color: AppColors.primaryDark),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${selected.name}: ${selected.description}',
                  style: AppTextTheme.caption.copyWith(
                    color: AppColors.primaryDark,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _showOrderSheet(
    BuildContext context,
    ServiceModel service,
    Set<String> selectedBenefits,
    List<PromoModel> availablePromos,
  ) {
    int quantity = service.minQty;
    String method = 'Jemput Kurir';
    int courierTip = 2000;
    String selectedPayment = 'Tunai (COD)';
    PromoModel? selectedPromo;
    final promoController = TextEditingController();
    String selectedAddressLabel = 'Rumah (Utama)';
    String selectedAddress = 'Jl. Merpati No. 12, Sukajadi';
    final addressNotesController = TextEditingController();

    final treatmentPackages = getTreatmentPackagesForService(service.id);
    LaundryTreatmentPackage selectedPackage =
        _selectedPackage ?? treatmentPackages.first;

    final fragranceOptions = getFragrancesForService(service.id);
    LaundryFragrance selectedFragrance =
        _selectedFragrance ?? fragranceOptions.first;

    final List<Map<String, dynamic>> paymentOptions = [
      {
        'id': 'Tunai (COD)',
        'title': 'Tunai / COD',
        'subtitle': 'Bayar di tempat saat kurir tiba atau di toko',
        'icon': Icons.payments_rounded,
      },
      {
        'id': 'QRIS',
        'title': 'QRIS Instan',
        'subtitle': 'Scan via GoPay, OVO, ShopeePay, BCA, dll',
        'icon': Icons.qr_code_2_rounded,
      },
      {
        'id': 'Transfer Bank',
        'title': 'Transfer Bank',
        'subtitle': 'Virtual Account BCA, Mandiri, BRI, BNI',
        'icon': Icons.account_balance_rounded,
      },
      {
        'id': 'E-Wallet',
        'title': 'E-Wallet',
        'subtitle': 'Saldo GoPay / OVO / DANA / ShopeePay',
        'icon': Icons.account_balance_wallet_rounded,
      },
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final servicePrice = quantity * selectedPackage.pricePerUnit;
          final appliedTip = method == 'Jemput Kurir' ? courierTip : 0;
          final discount = selectedPromo?.calculateDiscount(servicePrice) ?? 0;
          final grandTotal = (servicePrice + appliedTip - discount).clamp(
            0,
            999999999,
          );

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
                    Text('Konfirmasi Pesanan', style: AppTextTheme.h2),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      'Atur jumlah, voucher promo, dan metode pembayaran',
                      style: AppTextTheme.body.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Selected Benefits Chips
                    if (selectedBenefits.isNotEmpty) ...[
                      Text(
                        'Keunggulan Layanan Dipilih (${selectedBenefits.length})',
                        style: AppTextTheme.captionMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Wrap(
                        spacing: AppSpacing.xs,
                        runSpacing: 4,
                        children: selectedBenefits
                            .map(
                              (b) => Chip(
                                label: Text(
                                  b,
                                  style: AppTextTheme.caption.copyWith(
                                    fontSize: 11,
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                backgroundColor: AppColors.primaryLight
                                    .withValues(alpha: 0.5),
                                side: const BorderSide(
                                  color: AppColors.primary,
                                  width: 0.5,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // Quantity Stepper
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Estimasi Jumlah', style: AppTextTheme.h3),
                              Text(
                                'Minimal: ${service.minQty} ${service.unit}',
                                style: AppTextTheme.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.remove_circle_outline_rounded,
                              ),
                              color: quantity > service.minQty
                                  ? AppColors.primary
                                  : AppColors.disabledText,
                              onPressed: quantity > service.minQty
                                  ? () => setSheetState(() => quantity--)
                                  : null,
                            ),
                            Text(
                              '$quantity ${service.unit}',
                              style: AppTextTheme.h3.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.add_circle_outline_rounded,
                                color: AppColors.primary,
                              ),
                              onPressed: () => setSheetState(() => quantity++),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: AppSpacing.xl),

                    // Method Selection
                    Text(
                      'Metode Layanan',
                      style: AppTextTheme.captionMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: method == 'Jemput Kurir'
                                  ? AppColors.primaryLight
                                  : Colors.transparent,
                              side: BorderSide(
                                color: method == 'Jemput Kurir'
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            onPressed: () =>
                                setSheetState(() => method = 'Jemput Kurir'),
                            child: Text(
                              '🛵 Jemput Kurir',
                              style: AppTextTheme.captionMedium.copyWith(
                                color: method == 'Jemput Kurir'
                                    ? AppColors.primaryDark
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              backgroundColor: method == 'Antar Sendiri'
                                  ? AppColors.primaryLight
                                  : Colors.transparent,
                              side: BorderSide(
                                color: method == 'Antar Sendiri'
                                    ? AppColors.primary
                                    : AppColors.border,
                              ),
                            ),
                            onPressed: () =>
                                setSheetState(() => method = 'Antar Sendiri'),
                            child: Text(
                              '🏪 Antar Sendiri',
                              style: AppTextTheme.captionMedium.copyWith(
                                color: method == 'Antar Sendiri'
                                    ? AppColors.primaryDark
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: AppSpacing.xl),

                    // Package / Treatment Finishing Selection (Different prices for Setrika / Dirapikan)
                    Text(
                      'Paket Pengerjaan & Harga',
                      style: AppTextTheme.captionMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Tarif menyesuaikan apakah termasuk setrika & dirapikan',
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _buildPackageSelector(
                      packages: treatmentPackages,
                      selected: selectedPackage,
                      unit: service.unit,
                      onSelect: (pkg) {
                        setSheetState(() {
                          selectedPackage = pkg;
                          final updatedPrice = quantity * pkg.pricePerUnit;
                          if (selectedPromo != null &&
                              updatedPrice < selectedPromo!.minSpend) {
                            selectedPromo = null;
                          }
                        });
                      },
                    ),
                    const Divider(height: AppSpacing.xl),

                    // Fragrance Selection
                    Text(
                      'Pilihan Bau Pewangi',
                      style: AppTextTheme.captionMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _buildFragranceSelector(
                      fragrances: fragranceOptions,
                      selected: selectedFragrance,
                      onSelect: (f) =>
                          setSheetState(() => selectedFragrance = f),
                    ),

                    // Section Lokasi Jemput Kurir vs Antar Sendiri
                    if (method == 'Jemput Kurir') ...[
                      const Divider(height: AppSpacing.xl),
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
                                'Lokasi Jemput Pakaian',
                                style: AppTextTheme.captionMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          TextButton.icon(
                            icon: const Icon(
                              Icons.edit_location_alt_rounded,
                              size: 14,
                            ),
                            label: const Text(
                              'Ganti Alamat',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.primaryDark,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            onPressed: () {
                              _showAddressSelectionSheet(
                                context,
                                currentLabel: selectedAddressLabel,
                                currentAddress: selectedAddress,
                                onAddressSelected: (label, addr) {
                                  setSheetState(() {
                                    selectedAddressLabel = label;
                                    selectedAddress = addr;
                                  });
                                },
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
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
                                    selectedAddressLabel,
                                    style: AppTextTheme.caption.copyWith(
                                      color: AppColors.primaryDark,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: Text(
                                    selectedAddress,
                                    style: AppTextTheme.captionMedium.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            TextField(
                              controller: addressNotesController,
                              style: AppTextTheme.caption,
                              decoration: InputDecoration(
                                hintText: 'Catatan patokan untuk kurir (misal: Pagar hitam, samping warung)...',
                                hintStyle: AppTextTheme.caption.copyWith(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                                prefixIcon: const Icon(
                                  Icons.note_alt_outlined,
                                  size: 18,
                                  color: AppColors.textSecondary,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                isDense: true,
                                border: OutlineInputBorder(
                                  borderRadius: AppRadius.inputRadius,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Courier Tip Section (only for Jemput Kurir)
                      const Divider(height: AppSpacing.xl),
                      CourierTipSelector(
                        selectedTip: courierTip,
                        onTipChanged: (val) {
                          setSheetState(() => courierTip = val);
                        },
                      ),
                    ] else ...[
                      const Divider(height: AppSpacing.xl),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: AppRadius.cardRadius,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.storefront_rounded,
                              color: AppColors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Antar Mandiri ke Outlet',
                                    style: AppTextTheme.captionMedium.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Expres Laundry Cabang Pusat • Jl. Tebet Raya No. 42 (07.00 - 21.00 WIB)',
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
                    ],

                    const Divider(height: AppSpacing.xl),

                    // Promo Voucher Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Promo & Voucher Diskon',
                            style: AppTextTheme.captionMedium.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (selectedPromo != null)
                          TextButton(
                            onPressed: () => setSheetState(() {
                              selectedPromo = null;
                              promoController.clear();
                            }),
                            child: const Text(
                              'Hapus Promo',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),

                    // Applied Promo Banner or Chips
                    if (selectedPromo != null) ...[
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: AppRadius.cardRadius,
                          border: Border.all(color: AppColors.success),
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${selectedPromo!.title} (${selectedPromo!.code})',
                                    style: AppTextTheme.captionMedium.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.success,
                                    ),
                                  ),
                                  Text(
                                    'Hemat ${formatRupiah(discount)} untuk pesanan ini',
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
                      const SizedBox(height: AppSpacing.sm),
                    ] else ...[
                      // Quick Promo Chips
                      if (availablePromos.isNotEmpty)
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: availablePromos.map((promo) {
                              final isValid = servicePrice >= promo.minSpend;
                              return Padding(
                                padding: const EdgeInsets.only(
                                  right: AppSpacing.xs,
                                ),
                                child: ActionChip(
                                  avatar: const Icon(
                                    Icons.local_offer_rounded,
                                    size: 14,
                                    color: AppColors.primaryDark,
                                  ),
                                  label: Text(
                                    '${promo.code} (${promo.badgeText})',
                                    style: AppTextTheme.caption.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: isValid
                                          ? AppColors.primaryDark
                                          : AppColors.textMuted,
                                    ),
                                  ),
                                  backgroundColor: isValid
                                      ? AppColors.primaryLight
                                      : AppColors.surfaceVariant,
                                  onPressed: isValid
                                      ? () => setSheetState(
                                          () => selectedPromo = promo,
                                        )
                                      : () {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Min. transaksi ${formatRupiah(promo.minSpend)} untuk voucher ini.',
                                              ),
                                              backgroundColor:
                                                  AppColors.warning,
                                            ),
                                          );
                                        },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: promoController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                hintText: 'Ketik kode voucher (misal: BARU30)',
                                hintStyle: AppTextTheme.caption.copyWith(
                                  color: AppColors.textMuted,
                                ),
                                prefixIcon: const Icon(
                                  Icons.confirmation_number_outlined,
                                  size: 20,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: AppRadius.inputRadius,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          AppButton.primary(
                            text: 'Gunakan',
                            isFullWidth: false,
                            onPressed: () {
                              final code = promoController.text
                                  .trim()
                                  .toUpperCase();
                              if (code.isEmpty) return;
                              final match = availablePromos.firstWhere(
                                (p) => p.code == code,
                                orElse: () => const PromoModel(
                                  code: '',
                                  title: '',
                                  subtitle: '',
                                  description: '',
                                  expiryText: '',
                                  badgeText: '',
                                ),
                              );
                              if (match.code.isNotEmpty) {
                                if (servicePrice >= match.minSpend) {
                                  setSheetState(() => selectedPromo = match);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Voucher $code berhasil diterapkan!',
                                      ),
                                      backgroundColor: AppColors.success,
                                    ),
                                  );
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Minimal pesanan ${formatRupiah(match.minSpend)} untuk kode ini.',
                                      ),
                                      backgroundColor: AppColors.warning,
                                    ),
                                  );
                                }
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Kode voucher tidak ditemukan.',
                                    ),
                                    backgroundColor: AppColors.error,
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ],

                    const Divider(height: AppSpacing.xl),

                    // Payment Method Section
                    Text(
                      'Metode Pembayaran (Tunai & Non-Tunai)',
                      style: AppTextTheme.captionMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Column(
                      children: paymentOptions.map((opt) {
                        final isChosen = selectedPayment == opt['id'];
                        return InkWell(
                          onTap: () => setSheetState(
                            () => selectedPayment = opt['id'] as String,
                          ),
                          borderRadius: AppRadius.cardRadius,
                          child: Container(
                            margin: const EdgeInsets.only(
                              bottom: AppSpacing.xs,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isChosen
                                  ? AppColors.primaryLight.withValues(
                                      alpha: 0.3,
                                    )
                                  : AppColors.surface,
                              borderRadius: AppRadius.cardRadius,
                              border: Border.all(
                                color: isChosen
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: isChosen ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  opt['icon'] as IconData,
                                  color: isChosen
                                      ? AppColors.primaryDark
                                      : AppColors.textSecondary,
                                  size: 22,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        opt['title'] as String,
                                        style: AppTextTheme.captionMedium
                                            .copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: isChosen
                                                  ? AppColors.primaryDark
                                                  : AppColors.textPrimary,
                                            ),
                                      ),
                                      Text(
                                        opt['subtitle'] as String,
                                        style: AppTextTheme.caption.copyWith(
                                          color: AppColors.textSecondary,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  isChosen
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_off_rounded,
                                  color: isChosen
                                      ? AppColors.primary
                                      : AppColors.textMuted,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const Divider(height: AppSpacing.xl),

                    // Cost Breakdown
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: AppRadius.cardRadius,
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Paket Dipilih', style: AppTextTheme.caption),
                              Flexible(
                                child: Text(
                                  '${selectedPackage.title} (${formatRupiah(selectedPackage.pricePerUnit)}/${service.unit})',
                                  textAlign: TextAlign.right,
                                  style: AppTextTheme.captionMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Pewangi Dipilih', style: AppTextTheme.caption),
                              Text(
                                selectedFragrance.name,
                                style: AppTextTheme.captionMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: AppSpacing.sm),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  method == 'Jemput Kurir'
                                      ? 'Biaya Layanan Cucian'
                                      : 'Subtotal Layanan ($quantity ${service.unit})',
                                  style: AppTextTheme.caption,
                                ),
                              ),
                              Text(
                                method == 'Jemput Kurir'
                                    ? 'Ditimbang Kurir Saat Dijemput'
                                    : 'Subtotal: ${formatRupiah(servicePrice)}',
                                style: AppTextTheme.captionMedium.copyWith(
                                  fontWeight: method == 'Jemput Kurir' ? FontWeight.bold : FontWeight.normal,
                                  color: method == 'Jemput Kurir' ? AppColors.primaryDark : null,
                                ),
                              ),
                            ],
                          ),
                          if (method == 'Jemput Kurir') ...[
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: AppRadius.cardRadius,
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.scale_rounded, size: 16, color: AppColors.primaryDark),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'Bobot belum dihitung. Pakaian akan ditimbang langsung oleh kurir saat penjemputan (Tarif ${formatRupiah(selectedPackage.pricePerUnit)}/${service.unit}).',
                                      style: AppTextTheme.caption.copyWith(
                                        color: AppColors.primaryDark,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (discount > 0) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Diskon Promo (${selectedPromo?.code})',
                                    style: AppTextTheme.caption.copyWith(
                                      color: AppColors.success,
                                    ),
                                  ),
                                ),
                                Text(
                                  '-${formatRupiah(discount)}',
                                  style: AppTextTheme.captionMedium.copyWith(
                                    color: AppColors.success,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          if (appliedTip > 0) ...[
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Tip Kurir 🛵',
                                    style: AppTextTheme.caption.copyWith(
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ),
                                Text(
                                  '+${formatRupiah(appliedTip)}',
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
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total Pembayaran',
                                      style: AppTextTheme.bodyMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (method == 'Jemput Kurir')
                                      Text(
                                        'Menunggu Timbangan Kurir',
                                        style: AppTextTheme.caption.copyWith(
                                          color: AppColors.primaryDark,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Text(
                                formatRupiah(grandTotal),
                                style: AppTextTheme.h2.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    // Submit Action Button
                    AppButton.primary(
                      text: selectedPayment == 'Tunai (COD)'
                          ? 'Konfirmasi Pesanan (COD)'
                          : 'Lanjut Pembayaran ($selectedPayment)',
                      onPressed: () {
                        Navigator.of(ctx).pop();
                        _handleOrderSubmission(
                          service: service,
                          quantity: quantity,
                          method: method,
                          courierTip: appliedTip,
                          paymentMethod: selectedPayment,
                          promo: selectedPromo,
                          discountAmount: discount,
                          totalPrice: grandTotal,
                          pickupAddress: method == 'Jemput Kurir'
                              ? selectedAddress
                              : 'Expres Laundry Cabang Pusat (Antar Sendiri)',
                          pickupNotes: method == 'Jemput Kurir'
                              ? addressNotesController.text.trim()
                              : null,
                          fragrance: selectedFragrance.name,
                          treatmentOption: selectedPackage.title,
                          unitPrice: selectedPackage.pricePerUnit,
                        );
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

  void _showAddressSelectionSheet(
    BuildContext parentContext, {
    required String currentLabel,
    required String currentAddress,
    required void Function(String label, String address) onAddressSelected,
  }) {
    final customLabelController = TextEditingController();
    final customAddressController = TextEditingController();

    final savedAddresses = [
      {
        'label': 'Rumah (Utama)',
        'address': 'Jl. Merpati No. 12, Sukajadi',
        'icon': Icons.home_rounded,
      },
      {
        'label': 'Kantor',
        'address': 'Gedung Graha Lt. 3, Sudirman',
        'icon': Icons.business_rounded,
      },
      {
        'label': 'Kost',
        'address': 'Jl. Anggrek No. 5, Dago',
        'icon': Icons.apartment_rounded,
      },
    ];

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (modalCtx, setModalState) => Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(modalCtx).size.height * 0.85,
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
                  Text('Pilih Alamat Jemput Kurir', style: AppTextTheme.h2),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    'Pilih dari alamat tersimpan atau masukkan alamat baru',
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  ...savedAddresses.map((addr) {
                    final isSelected = currentAddress == addr['address'];
                    return InkWell(
                      onTap: () {
                        onAddressSelected(
                          addr['label'] as String,
                          addr['address'] as String,
                        );
                        Navigator.of(sheetCtx).pop();
                      },
                      borderRadius: AppRadius.cardRadius,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: AppSpacing.xs),
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primaryLight.withValues(alpha: 0.3)
                              : AppColors.surface,
                          borderRadius: AppRadius.cardRadius,
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                            width: isSelected ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              addr['icon'] as IconData,
                              color: isSelected
                                  ? AppColors.primaryDark
                                  : AppColors.textSecondary,
                              size: 22,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    addr['label'] as String,
                                    style: AppTextTheme.captionMedium.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: isSelected
                                          ? AppColors.primaryDark
                                          : AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    addr['address'] as String,
                                    style: AppTextTheme.caption.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isSelected
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_off_rounded,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: AppSpacing.md),
                  const Divider(),
                  const SizedBox(height: AppSpacing.xs),

                  Text(
                    'Atau Tambah Alamat Baru',
                    style: AppTextTheme.captionMedium.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    controller: customLabelController,
                    decoration: InputDecoration(
                      hintText: 'Nama Alamat (misal: Apartemen, Rumah Nenek)',
                      hintStyle: AppTextTheme.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                      prefixIcon: const Icon(Icons.tag_rounded, size: 18),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.inputRadius,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextField(
                    controller: customAddressController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText:
                          'Alamat lengkap (nama jalan, nomor rumah, RT/RW)',
                      hintStyle: AppTextTheme.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                      prefixIcon: const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: AppRadius.inputRadius,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppButton.primary(
                    text: 'Gunakan Alamat Ini',
                    onPressed: () {
                      final label = customLabelController.text.trim();
                      final addr = customAddressController.text.trim();
                      if (addr.isEmpty) {
                        ScaffoldMessenger.of(parentContext).showSnackBar(
                          const SnackBar(
                            content: Text('Alamat lengkap tidak boleh kosong!'),
                            backgroundColor: AppColors.warning,
                          ),
                        );
                        return;
                      }
                      onAddressSelected(
                        label.isEmpty ? 'Alamat Baru' : label,
                        addr,
                      );
                      Navigator.of(sheetCtx).pop();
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

  void _handleOrderSubmission({
    required ServiceModel service,
    required int quantity,
    required String method,
    required int courierTip,
    required String paymentMethod,
    required PromoModel? promo,
    required int discountAmount,
    required int totalPrice,
    required String pickupAddress,
    required String? pickupNotes,
    required String fragrance,
    required String treatmentOption,
    required int unitPrice,
  }) {
    if (paymentMethod == 'Tunai (COD)') {
      _createAndSaveOrder(
        service: service,
        quantity: quantity,
        courierTip: courierTip,
        paymentMethod: paymentMethod,
        paymentStatus: 'Belum Lunas',
        promo: promo,
        discountAmount: discountAmount,
        totalPrice: totalPrice,
        pickupAddress: pickupAddress,
        pickupNotes: pickupNotes,
        orderMethod: method,
        fragrance: fragrance,
        treatmentOption: treatmentOption,
        unitPrice: unitPrice,
      );
    } else {
      // Non-Cash Payment Flow (QRIS, Transfer Bank, E-Wallet)
      _showNonCashPaymentDialog(
        service: service,
        quantity: quantity,
        courierTip: courierTip,
        paymentMethod: paymentMethod,
        promo: promo,
        discountAmount: discountAmount,
        totalPrice: totalPrice,
        pickupAddress: pickupAddress,
        pickupNotes: pickupNotes,
        orderMethod: method,
        fragrance: fragrance,
        treatmentOption: treatmentOption,
        unitPrice: unitPrice,
      );
    }
  }

  void _showNonCashPaymentDialog({
    required ServiceModel service,
    required int quantity,
    required int courierTip,
    required String paymentMethod,
    required PromoModel? promo,
    required int discountAmount,
    required int totalPrice,
    required String pickupAddress,
    required String? pickupNotes,
    required String orderMethod,
    required String fragrance,
    required String treatmentOption,
    required int unitPrice,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.cardRadius),
        title: Row(
          children: [
            Icon(
              paymentMethod == 'QRIS'
                  ? Icons.qr_code_2_rounded
                  : paymentMethod == 'Transfer Bank'
                  ? Icons.account_balance_rounded
                  : Icons.account_balance_wallet_rounded,
              color: AppColors.primary,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text('Pembayaran $paymentMethod', style: AppTextTheme.h2),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Total yang harus dibayar:',
              style: AppTextTheme.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              formatRupiah(totalPrice),
              style: AppTextTheme.h1.copyWith(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Method Specific Instructions
            if (paymentMethod == 'QRIS') ...[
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
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Scan QRIS dengan aplikasi m-Banking atau E-Wallet pilihanmu.',
                textAlign: TextAlign.center,
                style: AppTextTheme.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ] else if (paymentMethod == 'Transfer Bank') ...[
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      'Nomor Virtual Account BCA',
                      style: AppTextTheme.caption,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '8801 2026 8912 3456',
                      style: AppTextTheme.h2.copyWith(
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextButton.icon(
                      icon: const Icon(Icons.copy_rounded, size: 16),
                      label: const Text('Salin Nomor Rekening'),
                      onPressed: () {
                        Clipboard.setData(
                          const ClipboardData(text: '8801202689123456'),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Nomor Virtual Account disalin!'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ] else ...[
              // E-Wallet
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: AppRadius.cardRadius,
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.primaryDark,
                      size: 40,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Simulasi Integrasi E-Wallet',
                      style: AppTextTheme.captionMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Pesanan akan diproses otomatis setelah saldo terpotong.',
                      textAlign: TextAlign.center,
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              // Save as Belum Lunas
              _createAndSaveOrder(
                service: service,
                quantity: quantity,
                courierTip: courierTip,
                paymentMethod: paymentMethod,
                paymentStatus: 'Belum Lunas',
                promo: promo,
                discountAmount: discountAmount,
                totalPrice: totalPrice,
                pickupAddress: pickupAddress,
                pickupNotes: pickupNotes,
                orderMethod: orderMethod,
                fragrance: fragrance,
                treatmentOption: treatmentOption,
                unitPrice: unitPrice,
              );
            },
            child: const Text('Bayar Nanti'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              // Save as Lunas
              _createAndSaveOrder(
                service: service,
                quantity: quantity,
                courierTip: courierTip,
                paymentMethod: paymentMethod,
                paymentStatus: 'Lunas',
                promo: promo,
                discountAmount: discountAmount,
                totalPrice: totalPrice,
                pickupAddress: pickupAddress,
                pickupNotes: pickupNotes,
                orderMethod: orderMethod,
                fragrance: fragrance,
                treatmentOption: treatmentOption,
                unitPrice: unitPrice,
              );
            },
            child: const Text('Saya Sudah Bayar (Lunas)'),
          ),
        ],
      ),
    );
  }

  void _createAndSaveOrder({
    required ServiceModel service,
    required int quantity,
    required int courierTip,
    required String paymentMethod,
    required String paymentStatus,
    required PromoModel? promo,
    required int discountAmount,
    required int totalPrice,
    required String pickupAddress,
    required String? pickupNotes,
    required String orderMethod,
    required String fragrance,
    required String treatmentOption,
    required int unitPrice,
  }) async {
    final currentUser = ref.read(authStateProvider).user;
    final customerName = (currentUser?.name.trim().isNotEmpty ?? false)
        ? currentUser!.name.trim()
        : 'Budi Santoso';
    final customerPhone = (currentUser?.phoneNumber.trim().isNotEmpty ?? false)
        ? currentUser!.phoneNumber.trim()
        : '081298765432';

    final newOrder = OrderModel(
      orderId:
          'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      serviceId: service.id,
      serviceName: orderMethod == 'Jemput Kurir'
          ? '${service.name} • $treatmentOption (Menunggu Timbangan Kurir)'
          : '${service.name} • $treatmentOption ($quantity ${service.unit})',
      status: orderMethod == 'Jemput Kurir'
          ? OrderStatus.kurirMenujuLokasi
          : OrderStatus.dijemput,
      scheduleText: orderMethod == 'Jemput Kurir'
          ? 'Estimasi jemput: Hari ini • Menunggu Timbangan Kurir'
          : 'Estimasi jemput: Hari ini',
      estimatedPrice: totalPrice - courierTip + discountAmount,
      tipCourier: courierTip,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus,
      promoCode: promo?.code,
      discountAmount: discountAmount,
      pickupAddress: pickupAddress,
      pickupNotes: pickupNotes,
      orderMethod: orderMethod,
      courierConfirmedWeight: null,
      isWeightConfirmedByCourier: orderMethod != 'Jemput Kurir',
      fragrance: fragrance,
      treatmentOption: treatmentOption,
      unitPrice: unitPrice,
      customerName: customerName,
      customerPhone: customerPhone,
      courierName: orderMethod == 'Jemput Kurir'
          ? 'Bambang (Kurir 1)'
          : 'Outlet Pusat (Antar Sendiri)',
      quantity: quantity,
      unit: service.unit,
      createdAt: DateTime.now(),
    );

    await ref.read(orderRepositoryProvider).createOrder(newOrder);
    ref.invalidate(activeOrderProvider);
    ref.invalidate(orderHistoryProvider);

    if (mounted) {
      final tipText = courierTip > 0
          ? ' • Tip: ${formatRupiah(courierTip)}'
          : '';
      final promoText = promo != null ? ' • Promo: ${promo.code}' : '';
      final locText = orderMethod == 'Jemput Kurir'
          ? ' • Jemput: $pickupAddress'
          : ' • Antar di Toko';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pesanan berhasil dibuat! ($paymentMethod - $paymentStatus • Pewangi: $fragrance$tipText$promoText$locText)',
          ),
          backgroundColor: paymentStatus == 'Lunas'
              ? AppColors.success
              : AppColors.primaryDark,
        ),
      );
    }
  }
}
