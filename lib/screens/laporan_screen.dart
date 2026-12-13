import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/transaksi_kas.dart';
import '../providers/kas_provider.dart';
import '../utils/format.dart';

/// Tab Laporan (pengayaan): rekap total per kategori + grafik batang.
///
/// Total per kategori dihitung dari daftar transaksi provider, diurutkan
/// dari yang terbesar. Panjang batang relatif terhadap kategori terbesar
/// pada kelompoknya (masuk/keluar dihitung terpisah).
class LaporanScreen extends StatelessWidget {
  const LaporanScreen({super.key});

  /// Jumlah per kategoriId untuk satu tipe transaksi.
  Map<String, int> _hitungPerKategori(
    List<TransaksiKas> transaksi,
    TipeTransaksi tipe,
  ) {
    final hasil = <String, int>{};
    for (final t in transaksi) {
      if (t.tipe == tipe) {
        hasil[t.kategoriId] = (hasil[t.kategoriId] ?? 0) + t.nominalRupiah;
      }
    }
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    final kas = context.watch<KasProvider>();

    if (kas.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final perKategoriMasuk = _hitungPerKategori(
      kas.transaksi,
      TipeTransaksi.masuk,
    );
    final perKategoriKeluar = _hitungPerKategori(
      kas.transaksi,
      TipeTransaksi.keluar,
    );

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
                    color: AppColors.teks,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Saldo saat ini: ${formatRupiah(kas.saldo)}',
                  style: const TextStyle(color: AppColors.teks),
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
        const SizedBox(height: 16),
        _BagianRekap(
          judul: 'Pemasukan per Kategori',
          perKategori: perKategoriMasuk,
          kas: kas,
          warna: AppColors.masuk,
        ),
        const SizedBox(height: 16),
        _BagianRekap(
          judul: 'Pengeluaran per Kategori',
          perKategori: perKategoriKeluar,
          kas: kas,
          warna: AppColors.keluar,
        ),
      ],
    );
  }
}

class _BagianRekap extends StatelessWidget {
  const _BagianRekap({
    required this.judul,
    required this.perKategori,
    required this.kas,
    required this.warna,
  });

  final String judul;
  final Map<String, int> perKategori;
  final KasProvider kas;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    final terurut = perKategori.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final terbesar = terurut.isEmpty ? 0 : terurut.first.value;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              judul,
              style: const TextStyle(
                color: AppColors.teks,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (terurut.isEmpty)
              const Text(
                'Belum ada data pada kelompok ini.',
                style: TextStyle(color: AppColors.textSecondary),
              )
            else
              ...terurut.map(
                (e) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              kas.namaKategori(e.key),
                              style: const TextStyle(color: AppColors.teks),
                            ),
                          ),
                          Text(
                            formatRupiah(e.value),
                            style: TextStyle(
                              color: warna,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: terbesar == 0 ? 0 : e.value / terbesar,
                          minHeight: 10,
                          color: warna,
                          backgroundColor: AppColors.kartuBatas,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
