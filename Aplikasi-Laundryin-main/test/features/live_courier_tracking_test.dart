import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/core/theme/app_theme.dart';
import 'package:laundryin/core/widgets/live_courier_tracking_sheet.dart';
import 'package:laundryin/features/cashier/presentation/cashier_screen.dart';
import 'package:laundryin/features/courier/presentation/courier_screen.dart';
import 'package:laundryin/features/order/presentation/home_screen.dart';

void main() {
  group('Live Courier Movement Tracking & Notification Tests', () {
    testWidgets('LiveCourierTrackingSheet renders visual map, telemetry, and waypoints',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () {
                  LiveCourierTrackingSheet.show(
                    context: ctx,
                    data: const CourierTrackingData(
                      courierName: 'Bambang Sutrisno',
                      orderId: '#ORD-202610-001',
                      currentPositionAddress: 'Jl. Tebet Barat Dalam No. 14',
                      distanceRemainingMeters: 850,
                      etaMinutes: 4,
                      speedKmH: 32,
                    ),
                  );
                },
                child: const Text('Open Map'),
              ),
            ),
          ),
        ),
      );

      // Open tracking sheet
      await tester.tap(find.text('Open Map'));
      await tester.pumpAndSettle();

      // Verify header, map, and telemetry metrics
      expect(find.text('Lacak Lokasi Kurir'), findsOneWidget);
      expect(find.text('#ORD-202610-001'), findsOneWidget);
      expect(find.text('GPS LIVE TRACKING'), findsOneWidget);
      expect(find.text('4 Menit'), findsOneWidget);
      expect(find.text('850 m'), findsOneWidget);
      expect(find.text('32 km/jam'), findsWidgets);
      expect(find.textContaining('Jl. Tebet Barat Dalam No. 14'), findsWidgets);
      expect(find.text('Bambang Sutrisno'), findsOneWidget);
      expect(find.text('Tahapan Perjalanan Kurir'), findsOneWidget);

      // Tap 'Refresh' GPS
      await tester.tap(find.text('Refresh'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Posisi GPS kurir diperbarui:'), findsOneWidget);

      // Close tracking sheet
      await tester.tap(find.byIcon(Icons.close_rounded).first);
      await tester.pumpAndSettle();
      expect(find.text('GPS LIVE TRACKING'), findsNothing);
    });

    testWidgets('HomeScreen displays Live Courier Movement Notification Banner on Home tab',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify active order and live courier notification banner on Home tab
      expect(
        find.text('Kurir Sedang Bergerak Menuju Lokasimu'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Bambang: Jl. Tebet Barat (850m • Est. 4 mnt tiba)'),
        findsOneWidget,
      );

      // Scroll to 'Lacak' button and tap
      final lacakBtn = find.text('Lacak');
      expect(lacakBtn, findsOneWidget);
      await tester.ensureVisible(lacakBtn);
      await tester.pumpAndSettle();
      await tester.tap(lacakBtn);
      await tester.pumpAndSettle();

      // Verify LiveCourierTrackingSheet opens with live GPS map
      expect(find.text('Lacak Lokasi Kurir'), findsOneWidget);
      expect(find.text('GPS LIVE TRACKING'), findsOneWidget);
    });

    testWidgets('CashierScreen displays Live Courier Radar Monitor and order tracking action',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const CashierScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify Courier Radar Banner
      expect(find.text('Pantau Kurir Lapangan (Live GPS)'), findsOneWidget);
      expect(find.text('Monitor Kurir'), findsOneWidget);

      // Tap 'Monitor Kurir'
      await tester.tap(find.text('Monitor Kurir'));
      await tester.pumpAndSettle();

      // Verify tracking sheet opens for cashier
      expect(find.text('Lacak Lokasi Kurir'), findsOneWidget);
      expect(find.text('GPS LIVE TRACKING'), findsOneWidget);

      // Close tracking sheet
      await tester.tap(find.byIcon(Icons.close_rounded).first);
      await tester.pumpAndSettle();

      // Verify individual order has 'Lacak Posisi Kurir'
      expect(find.text('Lacak Posisi Kurir'), findsWidgets);
    });

    testWidgets('CourierScreen broadcasts GPS checkpoints to customer and admin',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const CourierScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Verify GPS live broadcast bar on courier tasks
      expect(find.text('Siaran Lokasi GPS: Aktif'), findsWidgets);
      expect(find.text('🛵 Mulai Jalan'), findsWidgets);
      expect(find.text('📍 Dekat (850m)'), findsWidgets);

      // Tap checkpoint '📍 Dekat (850m)' on the first task
      await tester.tap(find.text('📍 Dekat (850m)').first);
      await tester.pumpAndSettle();

      // Verify broadcast notification snackbar
      expect(
        find.textContaining('Posisi GPS kurir "Mendekat (850m lagi)" berhasil disiarkan'),
        findsOneWidget,
      );
    });
  });
}
