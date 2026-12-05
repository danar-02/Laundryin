 import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/core/theme/app_theme.dart';
import 'package:laundryin/core/widgets/active_order_card.dart';
import 'package:laundryin/core/widgets/app_search_bar.dart';
import 'package:laundryin/core/widgets/laundry_bottom_nav.dart';
import 'package:laundryin/core/widgets/service_card.dart';
import 'package:laundryin/features/order/data/fake_order_repository.dart';
import 'package:laundryin/features/order/presentation/home_screen.dart';
import 'package:laundryin/features/order/presentation/order_providers.dart';

void main() {
  Widget buildTestWidget() {
    return ProviderScope(
      overrides: [
        orderRepositoryProvider.overrideWithValue(FakeOrderRepository()),
      ],
      child: MaterialApp(theme: AppTheme.lightTheme, home: const HomeScreen()),
    );
  }

  group('HomeScreen widget tests', () {
    testWidgets('renders header, promo banner, services, and bottom nav', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      // While loading
      await tester.pump(const Duration(milliseconds: 100));

      // After settling (FutureProvider resolves)
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      // Header elements always visible
      expect(find.textContaining('Barup!'), findsOneWidget);
      expect(find.byType(AppSearchBar), findsOneWidget);
      expect(find.byType(LaundryBottomNav), findsOneWidget);

      // Active order card should appear (data is preloaded in fake repo)
      expect(find.byType(ActiveOrderCard), findsOneWidget);

      // Drag to bring lower services into view
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -250));
      await tester.pumpAndSettle();

      expect(find.text('Cuci Kiloan', skipOffstage: false), findsOneWidget);
      expect(find.text('Cuci Satuan', skipOffstage: false), findsOneWidget);
      expect(find.byType(ServiceCard, skipOffstage: false), findsWidgets);
    });

    testWidgets('search bar filters service cards', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      final searchField = find.descendant(
        of: find.byType(AppSearchBar),
        matching: find.byType(TextField),
      );

      // Search for "Sepatu"
      await tester.enterText(searchField, 'Sepatu');
      await tester.pumpAndSettle();

      // After filtering, only Cuci Sepatu should remain
      expect(find.text('Cuci Sepatu', skipOffstage: false), findsOneWidget);
      expect(find.text('Cuci Kiloan', skipOffstage: false), findsNothing);
    });

    testWidgets(
      'tracking sheet opens and allows contacting outlet with quick message',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1000);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(buildTestWidget());
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();

        // Tap ActiveOrderCard to open tracking sheet
        final activeCard = find.byType(ActiveOrderCard);
        expect(activeCard, findsOneWidget);
        await tester.ensureVisible(activeCard);
        await tester.pumpAndSettle();
        await tester.tap(activeCard);
        await tester.pumpAndSettle();

        // Verify tracking sheet is open
        expect(find.text('Lacak Pesanan'), findsOneWidget);
        expect(find.text('Lokasi Jemput Pakaian'), findsOneWidget);
        expect(find.text('Hubungi Outlet'), findsOneWidget);

        // Tap 'Hubungi Outlet'
        final hubungiOutletBtn = find.text('Hubungi Outlet');
        await tester.ensureVisible(hubungiOutletBtn);
        await tester.pumpAndSettle();
        await tester.tap(hubungiOutletBtn);
        await tester.pumpAndSettle();

        // Verify Contact Outlet modal appears
        expect(find.text('Expres Laundry Outlet Pusat'), findsOneWidget);
        expect(find.text('Hubungi Langsung Outlet'), findsOneWidget);
        expect(find.text('WhatsApp Outlet'), findsOneWidget);
        expect(find.text('Telepon Langsung'), findsOneWidget);
        expect(find.text('Kirim Pesan ke Outlet'), findsOneWidget);

        // Tap a quick message template chip
        final templateChip = find.text('Kapan cucian saya siap diantar? ⏱️');
        await tester.ensureVisible(templateChip);
        await tester.pumpAndSettle();
        await tester.tap(templateChip);
        await tester.pumpAndSettle();

        // Tap send message button
        final sendButton = find.text('Kirim Pesan ke Outlet');
        await tester.ensureVisible(sendButton);
        await tester.pumpAndSettle();
        await tester.tap(sendButton);
        await tester.pumpAndSettle();

        // Verify confirmation dialog
        expect(find.text('Pesan Terkirim!'), findsOneWidget);
        expect(
          find.textContaining('Kapan cucian saya siap diantar?'),
          findsOneWidget,
        );
      },
    );
  });
}
