import 'package:flutter_test/flutter_test.dart';
import 'package:kas_ukm/app/app.dart';
import 'package:kas_ukm/providers/kas_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Smoke test Day 1: aplikasi terbuka ke Beranda dengan saldo Rp 0
// dan keadaan kosong (belum ada transaksi), tanpa error.
void main() {
  testWidgets('Beranda tampil dengan saldo dan keadaan kosong', (tester) async {
    SharedPreferences.setMockInitialValues({});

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
