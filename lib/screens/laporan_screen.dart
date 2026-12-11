import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../providers/kas_provider.dart';
import '../utils/format.dart';

/// Tab Laporan.
///
/// Day 1: ringkasan total dari provider.
/// Day 3 (pengayaan): rekap per kategori + grafik batang sederhana.
class LaporanScreen extends StatelessWidget {
  const LaporanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kas = context.watch<KasProvider>();

    if (kas.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ringkasan Kas',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Saldo saat ini: ${formatRupiah(kas.saldo)}',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  'Total pemasukan: ${formatRupiah(kas.totalMasuk)}',
                  style: const TextStyle(color: AppColors.masuk),
                ),
                const SizedBox(height: 4),
                Text(
                  'Total pengeluaran: ${formatRupiah(kas.totalKeluar)}',
                  style: const TextStyle(color: AppColors.keluar),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Rekap per kategori dan grafik batang dibuat pada Day 3 '
              '(fitur pengayaan).',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ),
      ],
    );
  }
}
