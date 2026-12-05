import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/core/theme/app_theme.dart';
import 'package:laundryin/core/widgets/active_order_card.dart';
import 'package:laundryin/core/widgets/status_chip.dart';
import 'package:laundryin/features/cashier/presentation/cashier_screen.dart';
import 'package:laundryin/features/courier/presentation/courier_screen.dart';
import 'package:laundryin/features/order/data/fake_order_repository.dart';
import 'package:laundryin/features/order/domain/order_model.dart';
import 'package:laundryin/features/order/domain/service_options.dart';
import 'package:laundryin/features/order/presentation/home_screen.dart';
import 'package:laundryin/features/order/presentation/order_providers.dart';
import 'package:laundryin/features/order/presentation/service_detail_screen.dart';

void main() {
  group('Fragrance & Distinct Package Pricing Unit Tests', () {
    test('returns expected fragrance options for clothes, shoes, and carpet', () {
      final clothesFragrances =
          getFragrancesForService('kiloan').map((f) => f.name).toList();
      expect(clothesFragrances, [
        'Snappy & Philux',
        'Akasia & Sakura',
        'Ocean Fresh / Aqua Fresh',
        'Downy (Red/Mystique)',
      ]);

      final shoeFragrances =
          getFragrancesForService('sepatu').map((f) => f.name).toList();
      expect(shoeFragrances, [
        'Bubble Gum & Apel',
        'Flap Shoes',
        'Spotless Shoe Care',
      ]);

      final carpetFragrances =
          getFragrancesForService('karpet').map((f) => f.name).toList();
      expect(carpetFragrances, [
        'Spotless Shoe',
        'Apple / Lemon Fresh',
      ]);
    });

    test(
      'treatment packages for every service have strictly distinct prices when without setrika or dirapikan',
      () {
        const serviceIds = [
          'kiloan',
          'express',
          'satuan',
          'sepatu',
          'karpet',
          'selimut',
        ];
        for (final id in serviceIds) {
          final packages = getTreatmentPackagesForService(id);
          expect(packages.length, greaterThanOrEqualTo(3));

          // Every treatment tier must have a unique price (no duplicate pricing)
          final prices = packages.map((p) => p.pricePerUnit).toList();
          expect(prices.toSet().length, prices.length,
              reason: 'Service $id has duplicate package prices: $prices');

          // Full treatment (first) must cost more than packages without setrika or dirapikan
          final fullPrice = packages.first.pricePerUnit;
          for (final pkg in packages.skip(1)) {
            expect(pkg.pricePerUnit, lessThan(fullPrice),
                reason: '${pkg.title} should be cheaper than full package');
          }
        }
      },
    );
  });

  group('Fragrance & Pricing Widget Tests', () {
    testWidgets(
      'ServiceDetailScreen allows choosing clothes fragrance and non-ironing package with updated price',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final fakeRepo = FakeOrderRepository();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              orderRepositoryProvider.overrideWithValue(fakeRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const ServiceDetailScreen(serviceId: 'kiloan'),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        // Check all 4 clothes fragrances exist on detail page
        expect(find.text('Snappy & Philux'), findsOneWidget);
        expect(find.text('Akasia & Sakura'), findsOneWidget);
        expect(find.text('Ocean Fresh / Aqua Fresh'), findsOneWidget);
        expect(find.text('Downy (Red/Mystique)'), findsOneWidget);

        // Select 'Cuci + Rapikan (Tanpa Setrika)' (Rp5.000 / kg)
        final tanpaSetrikaPkg = find.text('Cuci + Rapikan (Tanpa Setrika)');
        await tester.ensureVisible(tanpaSetrikaPkg);
        await tester.pumpAndSettle();
        await tester.tap(tanpaSetrikaPkg);
        await tester.pumpAndSettle();

        // StickyActionBar updates to Rp5.000/kg
        expect(find.text('Rp5.000/kg'), findsOneWidget);

        // Select 'Downy (Red/Mystique)' fragrance
        final downyChip = find.text('Downy (Red/Mystique)');
        await tester.ensureVisible(downyChip);
        await tester.pumpAndSettle();
        await tester.tap(downyChip);
        await tester.pumpAndSettle();

        // Open order modal
        await tester.tap(find.text('Pesan Sekarang'));
        await tester.pumpAndSettle();

        // Switch to Antar Sendiri so total price is computed directly (3 kg * Rp5.000 = Rp15.000)
        final antarSendiriBtn = find.text('🏪 Antar Sendiri');
        await tester.ensureVisible(antarSendiriBtn);
        await tester.pumpAndSettle();
        await tester.tap(antarSendiriBtn);
        await tester.pumpAndSettle();

        expect(find.text('Subtotal: Rp15.000'), findsOneWidget);
        expect(find.text('Rp15.000'), findsOneWidget);

        // Submit COD order
        final submitBtn = find.text('Konfirmasi Pesanan (COD)');
        await tester.ensureVisible(submitBtn);
        await tester.pumpAndSettle();
        await tester.tap(submitBtn);
        await tester.pumpAndSettle();

        final activeOrder = await fakeRepo.getActiveOrder();
        expect(activeOrder?.fragrance, 'Downy (Red/Mystique)');
        expect(activeOrder?.treatmentOption, 'Cuci + Rapikan (Tanpa Setrika)');
        expect(activeOrder?.unitPrice, 5000);
        expect(activeOrder?.estimatedPrice, 15000);
      },
    );

    testWidgets(
      'ServiceDetailScreen displays shoe fragrances for sepatu and carpet fragrances for karpet',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        // Sepatu
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              orderRepositoryProvider.overrideWithValue(FakeOrderRepository()),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const ServiceDetailScreen(serviceId: 'sepatu'),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        expect(find.text('Bubble Gum & Apel'), findsOneWidget);
        expect(find.text('Flap Shoes'), findsOneWidget);
        expect(find.text('Spotless Shoe Care'), findsOneWidget);
        expect(
          find.text('Fast Clean / Cuci Saja (Tanpa Semir & Rapikan)'),
          findsOneWidget,
        );

        // Karpet
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              orderRepositoryProvider.overrideWithValue(FakeOrderRepository()),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const ServiceDetailScreen(serviceId: 'karpet'),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        expect(find.text('Spotless Shoe'), findsOneWidget);
        expect(find.text('Apple / Lemon Fresh'), findsOneWidget);
        expect(
          find.text('Vakum & Bersih Debu Saja (Tanpa Cuci Basah & Rapikan)'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'HomeScreen displays fragrance and treatment details on ActiveOrderCard and tracking sheet',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final customOrder = OrderModel(
          orderId: 'ORD-SCENT-01',
          serviceId: 'kiloan',
          serviceName: 'Cuci Kiloan • Cuci + Rapikan (Tanpa Setrika)',
          status: OrderStatus.dicuci,
          scheduleText: 'Estimasi selesai: Besok',
          estimatedPrice: 20000,
          fragrance: 'Ocean Fresh / Aqua Fresh',
          treatmentOption: 'Cuci + Rapikan (Tanpa Setrika)',
          unitPrice: 5000,
          createdAt: DateTime.now(),
        );
        final fakeRepo = FakeOrderRepository();
        await fakeRepo.createOrder(customOrder);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              orderRepositoryProvider.overrideWithValue(fakeRepo),
            ],
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const HomeScreen(),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();

        expect(find.text('Mulai Rp4rb/kg'), findsOneWidget);
        expect(find.text('Mulai Rp8rb/item'), findsOneWidget);
        expect(
          find.textContaining('Pewangi: Ocean Fresh / Aqua Fresh'),
          findsOneWidget,
        );

        await tester.tap(find.byType(ActiveOrderCard));
        await tester.pumpAndSettle();

        expect(find.text('Ocean Fresh / Aqua Fresh'), findsOneWidget);
        expect(find.text('Cuci + Rapikan (Tanpa Setrika)'), findsOneWidget);
      },
    );

    testWidgets(
      'CourierScreen and CashierScreen display fragrance and treatment details',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        // CourierScreen
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const CourierScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Pewangi: Snappy & Philux'), findsOneWidget);

        // CashierScreen
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            child: MaterialApp(
              theme: AppTheme.lightTheme,
              home: const CashierScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('Pewangi: Snappy & Philux'), findsOneWidget);
      },
    );
  });
}
