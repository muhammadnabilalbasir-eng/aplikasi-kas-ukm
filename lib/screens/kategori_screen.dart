import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/kategori.dart';
import '../models/transaksi_kas.dart';
import '../providers/kas_provider.dart';

/// Tab Kategori: daftar kategori pemasukan & pengeluaran dari provider,
/// plus dialog tambah kategori baru (tersimpan di SQLite).
class KategoriScreen extends StatelessWidget {
  const KategoriScreen({super.key});

  Future<void> _tambahKategori(BuildContext context) async {
    final kas = context.read<KasProvider>();
    final namaCtrl = TextEditingController();
    var tipe = TipeTransaksi.masuk;

    final tersimpan = await showDialog<bool>(
      context: context,
      builder: (konteksDialog) => StatefulBuilder(
        builder: (konteksDialog, setDialogState) => AlertDialog(
          title: const Text('Tambah Kategori'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Nama kategori*',
                  hintText: 'Contoh: Dana Lomba',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<TipeTransaksi>(
                initialValue: tipe,
                decoration: const InputDecoration(labelText: 'Tipe*'),
                items: const [
                  DropdownMenuItem(
                    value: TipeTransaksi.masuk,
                    child: Text('Masuk'),
                  ),
                  DropdownMenuItem(
                    value: TipeTransaksi.keluar,
                    child: Text('Keluar'),
                  ),
                ],
                onChanged: (nilai) {
                  if (nilai != null) setDialogState(() => tipe = nilai);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(konteksDialog).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () async {
                final nama = namaCtrl.text.trim();
                if (nama.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nama kategori wajib diisi.')),
                  );
                  return;
                }
                final sukses = await kas.tambahKategoriBaru(
                  Kategori(
                    id: KasProvider.buatIdBaru(),
                    nama: nama,
                    tipe: tipe,
                  ),
                );
                if (konteksDialog.mounted) {
                  Navigator.of(konteksDialog).pop(sukses);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    namaCtrl.dispose();
    if (tersimpan == false && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(kas.errorMessage ?? 'Gagal menyimpan kategori.'),
        ),
      );
    }
  }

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
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _tambahKategori(context),
            icon: const Icon(Icons.add),
            label: const Text('Tambah Kategori'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ),
      ],
    );
  }

  Widget _judul(BuildContext context, String teks) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      teks,
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(color: AppColors.teks, fontWeight: FontWeight.bold),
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
        title: Text(nama, style: const TextStyle(color: AppColors.teks)),
      ),
    );
  }
}
