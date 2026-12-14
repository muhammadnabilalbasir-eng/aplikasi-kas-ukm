import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:kas_ukm/app/app.dart';
import 'package:kas_ukm/providers/kas_provider.dart';
import 'package:kas_ukm/services/database_service.dart';
import 'package:provider/provider.dart';

// Penyimpanan memakai SQLite; di lingkungan test database dijalankan
// lewat FFI. Tabel transaksi dikosongkan di setUpAll agar hasil test
// tidak bergantung pada isi database dari run sebelumnya.
// Urutan test disengaja: test "tambah transaksi" menulis satu data yang
// dipakai test pencarian sesudahnya.
void main() {
  setUpAll(() {
    DatabaseService.siapkanDatabase();
    // Hapus file database test agar test pertama selalu mulai dari
    // keadaan kosong yang sama di setiap run. Database sengaja TIDAK
    // dibuka di sini: handle yang dibuka di setUpAll membuat query di
    // dalam testWidgets hang (zona async berbeda).
    final dir = Directory('.dart_tool/sqflite_common_ffi/databases');
    if (dir.existsSync()) {
      for (final entitas in dir.listSync()) {
        if (entitas is File && entitas.path.contains('cinekas.db')) {
          entitas.deleteSync();
        }
      }
    }
  });

  Future<void> pompaAplikasi(WidgetTester tester) async {
    // Layar uji dibuat tinggi agar seluruh konten Beranda/form
    // (termasuk yang di bawah lipatan) ter-build oleh ListView.
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Pasang factory FFI di dalam zona testWidgets: di setUpAll platform
    // terbaca Android sehingga siapkanDatabase() tidak memasangnya,
    // dan database tidak akan pernah terbuka di test.
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    final kas = KasProvider();
    // Muat data di zona async nyata: operasi SQLite FFI tidak bisa
    // digerakkan pumpAndSettle di zona fake-async milik testWidgets.
    await tester.runAsync(() => kas.muatData());

    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: kas, child: const CineKasApp()),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Beranda tampil dengan saldo dan keadaan kosong', (tester) async {
    await pompaAplikasi(tester);

    expect(find.text('CineKas'), findsWidgets);
    expect(find.text('SALDO KAS'), findsOneWidget);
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

  testWidgets('Tambah transaksi valid tersimpan dan saldo berubah', (
    tester,
  ) async {
    await pompaAplikasi(tester);

    await tester.ensureVisible(find.text('Tambah Transaksi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tambah Transaksi'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Contoh: Iuran anggota Desember'),
      'Iuran Desember',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '50000'),
      '50000',
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simpan Transaksi'));
    await tester.pumpAndSettle();
    // Simpan menulis ke SQLite: jalankan ketukan + tunggu prosesnya
    // di zona async nyata (runAsync), baru kembali ke pump biasa.
    await tester.runAsync(() async {
      await tester.tap(find.text('Simpan Transaksi'));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();

    expect(find.text('Iuran Desember'), findsOneWidget);
    // Kartu saldo menampilkan nominal 50.000 setelah transaksi tersimpan
    // (format simbolnya mengikuti locale, jadi dicari sebagai substring).
    expect(find.textContaining('50.000'), findsWidgets);
  });

  testWidgets('Pencarian dan filter tipe di tab Transaksi', (tester) async {
    await pompaAplikasi(tester);

    await tester.tap(find.text('Transaksi'));
    await tester.pumpAndSettle();
    expect(find.text('Iuran Desember'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Cari judul transaksi…'),
      'pengeluaranxyz',
    );
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada yang cocok'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Cari judul transaksi…'),
      'Iuran',
    );
    await tester.pumpAndSettle();
    expect(find.text('Iuran Desember'), findsOneWidget);

    await tester.tap(find.text('Keluar'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ada yang cocok'), findsOneWidget);
  });
}
