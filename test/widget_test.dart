import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:kas_ukm/app/app.dart';
import 'package:kas_ukm/providers/kas_provider.dart';
import 'package:kas_ukm/services/database_service.dart';
import 'package:provider/provider.dart';

// Penyimpanan memakai SQLite; di lingkungan test database dijalankan
// lewat FFI (sqflite_common_ffi) sebelum aplikasi dipompa.
void main() {
  setUpAll(() {
    DatabaseService.siapkanFactoryDesktop();
  });

  Future<void> pompaAplikasi(WidgetTester tester) async {
    // Layar uji dibuat tinggi agar seluruh konten Beranda/form
    // (termasuk yang di bawah lipatan) ter-build oleh ListView.
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => KasProvider()..muatData(),
        child: const KasCinemaApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Beranda tampil dengan saldo dan keadaan kosong', (tester) async {
    await pompaAplikasi(tester);

    expect(find.text('KasCinema Sutha'), findsWidgets);
    expect(find.text('SALDO KAS UKM CINEMA SUTHA'), findsOneWidget);
    expect(find.text('Belum ada transaksi'), findsWidgets);
  });

  testWidgets('Form menolak simpan bila field wajib kosong', (tester) async {
    await pompaAplikasi(tester);

    await tester.ensureVisible(find.text('Tambah Transaksi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Judul*'), findsOneWidget);

    await tester.ensureVisible(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();

    expect(find.text('Judul wajib diisi'), findsOneWidget);
    expect(find.text('Nominal wajib diisi'), findsOneWidget);
  });
}
