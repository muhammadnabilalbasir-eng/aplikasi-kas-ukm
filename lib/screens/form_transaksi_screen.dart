import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// Layar form tambah/ubah transaksi.
///
/// Day 1 masih kerangka (diganti isian penuh + validasi pada Day 2,
/// target "Kemajuan 50%"). Rancangan field ada di docs/02_rancangan.md §4.3:
/// judul, nominal (Rp), tipe masuk/keluar, kategori, tanggal,
/// metode pembayaran, catatan.
class FormTransaksiScreen extends StatelessWidget {
  const FormTransaksiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Transaksi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Form transaksi dibuat pada Day 2',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Isi form: judul, nominal (Rp), tipe masuk/keluar, '
                    'kategori, tanggal, metode pembayaran, dan catatan — '
                    'dengan validasi wajib diisi dan nominal harus lebih '
                    'dari nol.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Kembali'),
          ),
        ],
      ),
    );
  }
}
