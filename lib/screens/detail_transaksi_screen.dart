import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/transaksi_kas.dart';
import '../providers/kas_provider.dart';
import '../utils/format.dart';
import 'form_transaksi_screen.dart';

/// Rincian satu transaksi: semua field, tombol Ubah dan Hapus.
///
/// Ubah membuka [FormTransaksiScreen] dengan mode ubah; bila berhasil
/// layar detail ikut ditutup agar daftar langsung menampilkan data baru.
/// Hapus selalu meminta konfirmasi lewat dialog sebelum data di SQLite
/// benar-benar dihapus.
class DetailTransaksiScreen extends StatelessWidget {
  const DetailTransaksiScreen({super.key, required this.transaksi});

  final TransaksiKas transaksi;

  Future<void> _ubah(BuildContext context) async {
    final berubah = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => FormTransaksiScreen(transaksiAwal: transaksi),
      ),
    );
    if (berubah == true && context.mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _hapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text(
          'Transaksi "${transaksi.judul}" senilai '
          '${formatRupiah(transaksi.nominalRupiah)} akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.keluar,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true || !context.mounted) return;

    final kas = context.read<KasProvider>();
    final sukses = await kas.hapusTransaksi(transaksi.id);
    if (!context.mounted) return;
    if (sukses) {
      Navigator.of(context).pop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(kas.errorMessage ?? 'Gagal menghapus.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final kas = context.watch<KasProvider>();
    final masuk = transaksi.isMasuk;

    Widget baris(String label, String nilai) => ListTile(
      title: Text(
        label,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
      subtitle: Text(
        nilai,
        style: const TextStyle(color: AppColors.teks, fontSize: 16),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Transaksi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaksi.judul,
                    style: const TextStyle(
                      color: AppColors.teks,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${masuk ? '+' : '-'}${formatRupiah(transaksi.nominalRupiah)}',
                    style: TextStyle(
                      color: masuk ? AppColors.masuk : AppColors.keluar,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                baris('Tipe', transaksi.tipe.label),
                baris('Kategori', kas.namaKategori(transaksi.kategoriId)),
                baris('Tanggal', formatTanggal(transaksi.tanggal)),
                baris('Metode Pembayaran', transaksi.metode),
                baris('Dicatat Oleh', transaksi.dicatatOleh),
                baris('Catatan', transaksi.catatan ?? '-'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _ubah(context),
                  icon: const Icon(Icons.edit),
                  label: const Text('Ubah'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _hapus(context),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Hapus'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.keluar,
                    side: const BorderSide(color: AppColors.keluar),
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
