import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryin/core/theme/app_theme.dart';
import 'package:laundryin/core/widgets/in_app_chat_sheet.dart';
import 'package:laundryin/features/cashier/presentation/cashier_screen.dart';
import 'package:laundryin/features/courier/presentation/courier_screen.dart';

void main() {
  group('In-App Live Chat & Payment Features Tests', () {
    testWidgets('InAppChatSheet renders recipient info and handles sending messages & auto-replies',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () {
                  InAppChatSheet.show(
                    context: ctx,
                    title: 'CS Outlet Laundryin Pusat',
                    subtitle: 'Admin Dimas • Respon 1-2 menit',
                    orderId: '#ORD-202610-001',
                    initialMessage: 'Halo kak! Ada yang bisa kami bantu terkait pesanan?',
                    quickReplies: const [
                      'Kapan cucian saya siap diantar? ⏱️',
                      'Pewangi pakaian jangan menyengat ya 🧼',
                    ],
                    autoReplyGenerator: (msg) {
                      if (msg.contains('siap')) {
                        return 'Pesanan sedang dalam proses QC kak!';
                      }
                      return 'Pesan kakak sudah kami terima!';
                    },
                  );
                },
                child: const Text('Open Chat'),
              ),
            ),
          ),
        ),
      );

      // Open the chat sheet
      await tester.tap(find.text('Open Chat'));
      await tester.pumpAndSettle();

      // Verify header, notice, and initial message
      expect(find.text('CS Outlet Laundryin Pusat'), findsOneWidget);
      expect(find.text('Admin Dimas • Respon 1-2 menit'), findsOneWidget);
      expect(find.text('#ORD-202610-001'), findsOneWidget);
      expect(find.textContaining('Live Chat Langsung di Aplikasi'), findsOneWidget);
      expect(find.text('Halo kak! Ada yang bisa kami bantu terkait pesanan?'), findsOneWidget);

      // Tap quick reply chip
      final quickChip = find.text('Kapan cucian saya siap diantar? ⏱️').first;
      expect(quickChip, findsOneWidget);
      await tester.tap(quickChip);
      await tester.pumpAndSettle();

      // Verify message sent (appears in chip and in bubble, so at least 2) & automated reply received
      expect(find.text('Kapan cucian saya siap diantar? ⏱️'), findsNWidgets(2));
      expect(find.text('Pesanan sedang dalam proses QC kak!'), findsOneWidget);

      // Type a custom message
      await tester.enterText(find.byType(TextField), 'Tolong jaga pakaian saya');
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Tolong jaga pakaian saya'), findsOneWidget);
      expect(find.text('Pesan kakak sudah kami terima!'), findsOneWidget);
    });

    testWidgets('CashierScreen displays Bukti Transfer dialog for bank transfer orders',
        (tester) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const CashierScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Find 'Lihat Bukti Transfer' for ORD-202610-003
      final buktiTransferBtn = find.text('Lihat Bukti Transfer');
      expect(buktiTransferBtn, findsOneWidget);

      await tester.tap(buktiTransferBtn);
      await tester.pumpAndSettle();

      // Verify electronic transfer slip dialog
      expect(find.text('BUKTI TRANSFER'), findsOneWidget);
      expect(find.text('TRANSFER BERHASIL'), findsOneWidget);
      expect(find.text('BCA (Bank Central Asia)'), findsWidgets);
      expect(find.text('AHMAD FAUZI'), findsOneWidget);
      expect(find.text('TRX-BCA-98234123'), findsOneWidget);
      expect(find.text('Rp40.000'), findsOneWidget);
      expect(find.textContaining('Terverifikasi Otomatis'), findsOneWidget);
      expect(find.text('Cetak Bukti'), findsOneWidget);

      // Close dialog
      await tester.tap(find.text('Tutup'));
      await tester.pumpAndSettle();
      expect(find.text('BUKTI TRANSFER'), findsNothing);
    });

    testWidgets('CashierScreen verifies courier cash deposit and confirms order as Lunas',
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

      // Verify courier cash deposit notification on ORD-202610-001
      expect(
        find.textContaining('Konfirmasi Setoran dari Bambang (Kurir 1)'),
        findsOneWidget,
      );
      final periksaBtn = find.text('Periksa Setoran Kurir');
      expect(periksaBtn, findsOneWidget);

      await tester.tap(periksaBtn);
      await tester.pumpAndSettle();

      // Verify deposit details modal
      expect(find.text('Konfirmasi Setoran Kurir'), findsOneWidget);
      expect(find.text('Bambang (Kurir 1)'), findsWidgets);
      expect(find.text('Barup'), findsWidgets);
      expect(find.text('Rp33.000'), findsOneWidget);
      expect(find.text('Konfirmasi Uang Tunai Diterima (Lunas)'), findsOneWidget);

      // Confirm cash received by cashier
      await tester.tap(find.text('Konfirmasi Uang Tunai Diterima (Lunas)'));
      await tester.pumpAndSettle();

      // Verify order is now marked Lunas and verified badge is shown
      expect(find.textContaining('berhasil diverifikasi kasir! Pesanan Lunas.'), findsOneWidget);
      expect(
        find.textContaining('Setoran tunai dari Bambang (Kurir 1) telah diterima Kasir (Lunas)'),
        findsOneWidget,
      );
    });

    testWidgets('CourierScreen provides in-app direct chat option when contacting customer',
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

      // Tap 'Hubungi'
      final hubungiBtn = find.text('Hubungi').first;
      await tester.tap(hubungiBtn);
      await tester.pumpAndSettle();

      // Verify In-App Direct Chat option exists
      expect(find.text('Live Chat di Aplikasi'), findsOneWidget);
      expect(find.text('Chat langsung pelanggan tanpa WhatsApp'), findsOneWidget);
      expect(find.text('Buka Chat'), findsOneWidget);

      // Tap 'Buka Chat'
      await tester.tap(find.text('Buka Chat'));
      await tester.pumpAndSettle();

      // Verify In-App Chat opens with customer
      expect(find.text('Pelanggan: Budi Santoso'), findsOneWidget);
      expect(find.textContaining('Saya sudah tiba di depan rumah kak 🛵'), findsOneWidget);

      // Send quick message in-app
      await tester.tap(find.text('Saya sudah tiba di depan rumah kak 🛵'));
      await tester.pumpAndSettle();

      expect(find.textContaining('langsung keluar membukakan pagar!'), findsOneWidget);
    });
  });
}
