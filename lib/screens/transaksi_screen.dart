import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../providers/kas_provider.dart';
import 'beranda_screen.dart';

/// Tab Transaksi: daftar riwayat.
///
/// Day 1: daftar + keadaan kosong/salah termuat dari provider.
/// Day 2: pencarian & filter (getter `transaksiTersaring` sudah disiapkan
/// di provider), detail/ubah/hapus, dan form isian penuh.
class TransaksiScreen extends StatelessWidget {
  const TransaksiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kas = context.watch<KasProvider>();

    if (kas.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (kas.transaksi.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (kas.errorMessage != null)
            ListTile(
              leading: const Icon(Icons.error_outline, color: AppColors.keluar),
              title: Text(kas.errorMessage!),
              trailing: TextButton(
                onPressed: () => kas.muatData(),
                child: const Text('Coba lagi'),
              ),
            ),
          const SizedBox(height: 24),
          const Icon(
            Icons.receipt_long_outlined,
            size: 56,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum ada transaksi',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tekan tombol + untuk mencatat transaksi kas pertama.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: kas.transaksiTerbaru.length,
      itemBuilder: (context, indeks) =>
          BarisTransaksi(transaksi: kas.transaksiTerbaru[indeks], kas: kas),
    );
  }
}
