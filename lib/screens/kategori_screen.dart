import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/transaksi_kas.dart';
import '../providers/kas_provider.dart';

/// Tab Kategori: daftar kategori pemasukan & pengeluaran dari provider.
class KategoriScreen extends StatelessWidget {
  const KategoriScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kas = context.watch<KasProvider>();

    if (kas.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _judul(context, 'Pemasukan'),
        ...kas
            .kategoriUntuk(TipeTransaksi.masuk)
            .map(
              (k) => _ItemKategori(
                nama: k.nama,
                ikon: Icons.arrow_circle_down,
                warna: AppColors.masuk,
              ),
            ),
        const SizedBox(height: 16),
        _judul(context, 'Pengeluaran'),
        ...kas
            .kategoriUntuk(TipeTransaksi.keluar)
            .map(
              (k) => _ItemKategori(
                nama: k.nama,
                ikon: Icons.arrow_circle_up,
                warna: AppColors.keluar,
              ),
            ),
        const SizedBox(height: 16),
        const Text(
          'Tambah/ubah kategori menyusul pada Day 2-3 bersama form transaksi.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _judul(BuildContext context, String teks) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      teks,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
    ),
  );
}

class _ItemKategori extends StatelessWidget {
  const _ItemKategori({
    required this.nama,
    required this.ikon,
    required this.warna,
  });

  final String nama;
  final IconData ikon;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(ikon, color: warna),
        title: Text(nama, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}
