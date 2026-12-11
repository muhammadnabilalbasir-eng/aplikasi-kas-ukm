import 'package:flutter_test/flutter_test.dart';
import 'package:kas_ukm/app/app.dart';
import 'package:kas_ukm/providers/kas_provider.dart';
import 'package:kas_ukm/services/database_service.dart';
import 'package:provider/provider.dart';

// Smoke test Day 1: aplikasi terbuka ke Beranda dengan saldo Rp 0
// dan keadaan kosong (belum ada transaksi), tanpa error.
// Penyimpanan memakai SQLite; di lingkungan test database dijalankan
// lewat FFI (sqflite_common_ffi) sebelum aplikasi dipompa.
void main() {
  setUpAll(() {
    DatabaseService.siapkanFactoryDesktop();
  });

  testWidgets('Beranda tampil dengan saldo dan keadaan kosong', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => KasProvider()..muatData(),
        child: const KasCinemaApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KasCinema Sutha'), findsWidgets);
    expect(find.text('SALDO KAS UKM CINEMA SUTHA'), findsOneWidget);
    expect(find.text('Belum ada transaksi'), findsWidgets);
  });
}
