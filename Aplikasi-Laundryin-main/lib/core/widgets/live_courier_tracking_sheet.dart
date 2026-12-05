import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_theme.dart';
import 'app_button.dart';

/// Data model representing the real-time movement and location of a courier.
class CourierTrackingData {
  final String courierName;
  final String courierPhone;
  final String vehiclePlate;
  final String orderId;
  final String customerName;
  final String customerAddress;
  final String outletAddress;
  final String currentPositionAddress;
  final int distanceRemainingMeters;
  final int etaMinutes;
  final int speedKmH;
  final int batteryPercent;
  final double routeProgress; // 0.0 to 1.0
  final String statusDescription;

  const CourierTrackingData({
    this.courierName = 'Bambang Sutrisno',
    this.courierPhone = '0813-8899-7711',
    this.vehiclePlate = 'Honda Vario • B 1234 XYZ',
    required this.orderId,
    this.customerName = 'Barup',
    this.customerAddress = 'Jl. Merpati No. 12, Sukajadi',
    this.outletAddress = 'Laundryin Outlet Pusat (Jl. Tebet Raya No. 42)',
    this.currentPositionAddress = 'Jl. Tebet Barat Dalam No. 14',
    this.distanceRemainingMeters = 850,
    this.etaMinutes = 4,
    this.speedKmH = 32,
    this.batteryPercent = 88,
    this.routeProgress = 0.72,
    this.statusDescription = 'Sedang meluncur di jalan utama menuju alamatmu',
  });
}

/// Interactive visual Map Widget simulating live GPS tracking and courier movement.
class LiveCourierMapWidget extends StatelessWidget {
  final CourierTrackingData data;
  final double height;

  const LiveCourierMapWidget({
    super.key,
    required this.data,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B), // Slate dark map background
        borderRadius: AppRadius.cardRadius,
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.cardRadius,
        child: Stack(
          children: [
            // 1. Map Grid and Roads simulation
            CustomPaint(
              size: Size(double.infinity, height),
              painter: _MapGridPainter(progress: data.routeProgress),
            ),

            // 2. Top-left Status Overlay: GPS Status
            Positioned(
              top: 10,
              left: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: AppRadius.pillRadius,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF22C55E), // Live green
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'GPS LIVE TRACKING',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 3. Top-right Speed badge
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: AppRadius.pillRadius,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.speed_rounded, color: Colors.amber, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '${data.speedKmH} km/jam',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 4. Origin Marker (Outlet Pusat)
            Positioned(
              bottom: 24,
              left: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.storefront_rounded, color: Colors.white, size: 14),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Outlet',
                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            // 5. Courier Moving Position Pin
            Positioned(
              top: height * 0.42,
              left: (data.routeProgress.clamp(0.2, 0.85)) * 260 + 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: AppRadius.pillRadius,
                      border: Border.all(color: AppColors.primaryDark),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: Text(
                      data.courierName.split(' ')[0],
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 9,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.two_wheeler_rounded,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // 6. Destination Marker (Customer House)
            Positioned(
              top: 24,
              right: 20,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.4),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.location_on_rounded, color: Colors.white, size: 14),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Tujuan',
                      style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            // 7. Bottom Current Location Bar
            Positioned(
              bottom: 8,
              left: 10,
              right: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.85),
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.navigation_rounded, color: Color(0xFF38BDF8), size: 14),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Posisi Kurir: ${data.currentPositionAddress}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  final double progress;

  _MapGridPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = const Color(0xFF334155).withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // Draw stylized road grid
    for (double i = 0; i < size.width; i += 40) {
      canvas.drawLine(Offset(i, 0), Offset(i, size.height), bgPaint);
    }
    for (double i = 0; i < size.height; i += 40) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), bgPaint);
    }

    // Draw main delivery route line
    final routePath = Path();
    routePath.moveTo(35, size.height - 35);
    routePath.quadraticBezierTo(
      size.width * 0.45,
      size.height * 0.65,
      size.width - 35,
      35,
    );

    // Traveled path (Active Cyan/Primary)
    final traveledPaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4.0;

    canvas.drawPath(routePath, traveledPaint);

    // Subtle glow
    final glowPaint = Paint()
      ..color = const Color(0xFF38BDF8).withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8.0;

    canvas.drawPath(routePath, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Live Courier Tracking Bottom Sheet for Customer & Admin.
class LiveCourierTrackingSheet extends StatefulWidget {
  final CourierTrackingData data;
  final VoidCallback? onChatCourier;
  final VoidCallback? onCallCourier;

  const LiveCourierTrackingSheet({
    super.key,
    required this.data,
    this.onChatCourier,
    this.onCallCourier,
  });

  static Future<void> show({
    required BuildContext context,
    required CourierTrackingData data,
    VoidCallback? onChatCourier,
    VoidCallback? onCallCourier,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => LiveCourierTrackingSheet(
        data: data,
        onChatCourier: onChatCourier,
        onCallCourier: onCallCourier,
      ),
    );
  }

  @override
  State<LiveCourierTrackingSheet> createState() => _LiveCourierTrackingSheetState();
}

class _LiveCourierTrackingSheetState extends State<LiveCourierTrackingSheet> {
  late int _distance;
  late int _eta;
  late int _speed;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _distance = widget.data.distanceRemainingMeters;
    _eta = widget.data.etaMinutes;
    _speed = widget.data.speedKmH;
  }

  void _simulateRefreshGps() {
    setState(() => _isRefreshing = true);
    // Microtask update simulation
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
          _distance = (_distance - 80).clamp(100, 2000);
          _eta = (_distance / 200).ceil().clamp(1, 15);
          _speed = 34;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Posisi GPS kurir diperbarui: $_distance meter lagi (Est. $_eta menit tiba)',
            ),
            backgroundColor: AppColors.primaryDark,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;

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
              // Handle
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

              // Header Bar
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: AppRadius.cardRadius,
                    ),
                    child: const Icon(
                      Icons.navigation_rounded,
                      color: AppColors.primaryDark,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                'Lacak Lokasi Kurir',
                                style: AppTextTheme.h2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: AppRadius.pillRadius,
                              ),
                              child: Text(
                                data.orderId,
                                style: AppTextTheme.caption.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Pantau pergerakan kurir secara real-time',
                          style: AppTextTheme.caption.copyWith(color: AppColors.textSecondary),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.md),

              // Telemetry Summary Card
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
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  data.statusDescription,
                                  style: AppTextTheme.captionMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primaryDark,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        InkWell(
                          onTap: _isRefreshing ? null : _simulateRefreshGps,
                          borderRadius: BorderRadius.circular(4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.refresh_rounded,
                                size: 14,
                                color: AppColors.primaryDark,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                'Refresh',
                                style: AppTextTheme.caption.copyWith(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTelemetryItem(
                            icon: Icons.timer_outlined,
                            label: 'Estimasi Tiba',
                            value: '$_eta Menit',
                            color: AppColors.primaryDark,
                          ),
                        ),
                        Container(width: 1, height: 36, color: AppColors.border),
                        Expanded(
                          child: _buildTelemetryItem(
                            icon: Icons.pin_drop_outlined,
                            label: 'Sisa Jarak',
                            value: '$_distance m',
                            color: AppColors.primaryDark,
                          ),
                        ),
                        Container(width: 1, height: 36, color: AppColors.border),
                        Expanded(
                          child: _buildTelemetryItem(
                            icon: Icons.speed_rounded,
                            label: 'Kecepatan',
                            value: '$_speed km/jam',
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Interactive Visual Map
              LiveCourierMapWidget(data: data, height: 210),

              const SizedBox(height: AppSpacing.md),

              // Courier Identity and Direct Action Bar
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.cardRadius,
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primaryLight,
                      child: const Icon(
                        Icons.two_wheeler_rounded,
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
                            data.courierName,
                            style: AppTextTheme.bodyMedium.copyWith(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            data.vehiclePlate,
                            style: AppTextTheme.caption.copyWith(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    if (widget.onChatCourier != null)
                      ElevatedButton.icon(
                        icon: const Icon(Icons.chat_bubble_rounded, size: 14),
                        label: const Text('Chat', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                          widget.onChatCourier!();
                        },
                      ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.md),

              // Step-by-step route waypoints
              Text(
                'Tahapan Perjalanan Kurir',
                style: AppTextTheme.captionMedium.copyWith(fontWeight: FontWeight.bold),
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
                  children: [
                    _buildWaypointStep(
                      title: 'Outlet Laundryin Pusat',
                      subtitle: 'Kurir mengambil pesanan & berangkat',
                      time: '10.00 WIB',
                      isDone: true,
                    ),
                    _buildWaypointStep(
                      title: data.currentPositionAddress,
                      subtitle: 'Posisi kurir saat ini (Kecepatan $_speed km/h)',
                      time: '10.15 WIB (Live)',
                      isDone: true,
                      isCurrent: true,
                    ),
                    _buildWaypointStep(
                      title: 'Jl. Merpati Utama',
                      subtitle: 'Memasuki kawasan Sukajadi',
                      time: 'Estimasi: 10.22 WIB',
                      isDone: false,
                    ),
                    _buildWaypointStep(
                      title: data.customerAddress,
                      subtitle: 'Tiba di alamat pelanggan',
                      time: 'Estimasi: 10.25 WIB',
                      isDone: false,
                      isLast: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),
              AppButton.primary(
                text: 'Tutup Lacak Kurir',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTelemetryItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: AppTextTheme.caption.copyWith(color: AppColors.textSecondary, fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildWaypointStep({
    required String title,
    required String subtitle,
    required String time,
    required bool isDone,
    bool isCurrent = false,
    bool isLast = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCurrent
                      ? AppColors.primary
                      : isDone
                          ? AppColors.success
                          : AppColors.border,
                  border: Border.all(
                    color: isCurrent ? AppColors.primaryLight : Colors.white,
                    width: 2,
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: isDone ? AppColors.success : AppColors.border,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          style: AppTextTheme.captionMedium.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isCurrent ? AppColors.primaryDark : AppColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        time,
                        style: AppTextTheme.caption.copyWith(
                          color: isCurrent ? AppColors.primaryDark : AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: AppTextTheme.caption.copyWith(color: AppColors.textSecondary, fontSize: 11),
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
