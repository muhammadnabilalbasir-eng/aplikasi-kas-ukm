import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/transaksi_kas.dart';
import '../providers/kas_provider.dart';
import 'beranda_screen.dart';

/// Tab Transaksi: cari judul, filter tipe, dan daftar riwayat.
///
/// Kata kunci & filter disimpan di [KasProvider]; daftar yang tampil adalah
/// `transaksiTersaring`. Baris diketuk membuka detail (ubah/hapus).
class TransaksiScreen extends StatelessWidget {
  const TransaksiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kas = context.watch<KasProvider>();

    if (kas.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final tersaring = kas.transaksiTersaring;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Cari judul transaksi…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: kas.kataKunci.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => kas.setKataKunci(''),
                    ),
            ),
            onChanged: kas.setKataKunci,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              _ChipFilter(
                label: 'Semua',
                aktif: kas.filterTipe == FilterTipe.semua,
                onTap: () => kas.setFilterTipe(FilterTipe.semua),
              ),
              const SizedBox(width: 8),
              _ChipFilter(
                label: 'Masuk',
                aktif: kas.filterTipe == FilterTipe.masuk,
                onTap: () => kas.setFilterTipe(FilterTipe.masuk),
              ),
              const SizedBox(width: 8),
              _ChipFilter(
                label: 'Keluar',
                aktif: kas.filterTipe == FilterTipe.keluar,
                onTap: () => kas.setFilterTipe(FilterTipe.keluar),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (kas.errorMessage != null)
          ListTile(
            leading: const Icon(Icons.error_outline, color: AppColors.keluar),
            title: Text(kas.errorMessage!),
            trailing: TextButton(
              onPressed: () => kas.muatData(),
              child: const Text('Coba lagi'),
            ),
          ),
        Expanded(
          child: kas.transaksi.isEmpty
              ? _keadaanKosong()
              : tersaring.isEmpty
              ? _tidakAdaHasil(context, kas)
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  itemCount: tersaring.length,
                  itemBuilder: (context, indeks) =>
                      BarisTransaksi(transaksi: tersaring[indeks], kas: kas),
                ),
        ),
      ],
    );
  }

  Widget _keadaanKosong() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: const [
        SizedBox(height: 24),
        Icon(
          Icons.receipt_long_outlined,
          size: 56,
          color: AppColors.textSecondary,
        ),
        SizedBox(height: 12),
        Text(
          'Belum ada transaksi',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.teks, fontWeight: FontWeight.bold),
        ),
        SizedBox(height: 4),
        Text(
          'Tekan tombol + untuk mencatat transaksi kas pertama.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _tidakAdaHasil(BuildContext context, KasProvider kas) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 24),
        const Icon(Icons.search_off, size: 56, color: AppColors.textSecondary),
        const SizedBox(height: 12),
        const Text(
          'Tidak ada yang cocok',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.teks, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'Coba kata kunci lain atau ubah filter tipe.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 16),
        Center(
          child: FilledButton(
            onPressed: () {
              kas.setKataKunci('');
              kas.setFilterTipe(FilterTipe.semua);
            },
            child: const Text('Atur Ulang Pencarian'),
          ),
        ),
      ],
    );
  }
}

class _ChipFilter extends StatelessWidget {
  const _ChipFilter({
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: aktif,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.utama,
      labelStyle: TextStyle(
        color: aktif ? Colors.white : AppColors.teks,
        fontWeight: FontWeight.bold,
      ),
      backgroundColor: AppColors.kartu,
    );
  }
}
