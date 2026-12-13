import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/transaksi_kas.dart';
import '../providers/kas_provider.dart';
import '../utils/format.dart';
import 'detail_transaksi_screen.dart';
import 'form_transaksi_screen.dart';

/// Tab Beranda: saldo, ringkasan masuk/keluar, dan transaksi terbaru.
class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final kas = context.watch<KasProvider>();

    if (kas.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (kas.errorMessage != null) ...[
          _BannerError(
            pesan: kas.errorMessage!,
            onCobaLagi: () => kas.muatData(),
          ),
          const SizedBox(height: 12),
        ],
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Image.asset(
              'assets/logo.png',
              height: 54,
              fit: BoxFit.contain,
              semanticLabel: 'Logo Cinema UINSutha',
            ),
          ),
        ),
        const SizedBox(height: 12),
        _KartuSaldo(kas: kas),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _KartuRingkasan(
                ikon: Icons.arrow_circle_down,
                label: 'Pemasukan',
                nilai: kas.totalMasuk,
                warna: AppColors.masuk,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _KartuRingkasan(
                ikon: Icons.arrow_circle_up,
                label: 'Pengeluaran',
                nilai: kas.totalKeluar,
                warna: AppColors.keluar,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Transaksi Terbaru',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (kas.transaksi.isEmpty)
          _KeadaanKosong(
            onTambah: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const FormTransaksiScreen(),
              ),
            ),
          )
        else
          ...kas.transaksiTerbaru
              .take(5)
              .map((t) => _BarisTransaksi(transaksi: t, kas: kas)),
      ],
    );
  }
}

class _BannerError extends StatelessWidget {
  const _BannerError({required this.pesan, required this.onCobaLagi});

  final String pesan;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.keluar.withValues(alpha: 0.15),
      child: ListTile(
        leading: const Icon(Icons.error_outline, color: AppColors.keluar),
        title: Text(pesan),
        trailing: TextButton(
          onPressed: onCobaLagi,
          child: const Text('Coba lagi'),
        ),
      ),
    );
  }
}

class _KartuSaldo extends StatelessWidget {
  const _KartuSaldo({required this.kas});

  final KasProvider kas;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [AppColors.utama, AppColors.aksen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.movie, color: AppColors.latar),
              SizedBox(width: 8),
              Text(
                'SALDO KAS UKM CINEMA SUTHA',
                style: TextStyle(
                  color: AppColors.latar,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatRupiah(kas.saldo),
            style: const TextStyle(
              color: AppColors.latar,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuRingkasan extends StatelessWidget {
  const _KartuRingkasan({
    required this.ikon,
    required this.label,
    required this.nilai,
    required this.warna,
  });

  final IconData ikon;
  final String label;
  final int nilai;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, color: warna),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Text(
              formatRupiah(nilai),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeadaanKosong extends StatelessWidget {
  const _KeadaanKosong({required this.onTambah});

  final VoidCallback onTambah;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Belum ada transaksi',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Catat pemasukan atau pengeluaran kas pertama UKM di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onTambah,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Transaksi'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Satu baris transaksi; diketuk untuk membuka detail (ubah/hapus).
class BarisTransaksi extends StatelessWidget {
  const BarisTransaksi({super.key, required this.transaksi, required this.kas});

  final TransaksiKas transaksi;
  final KasProvider kas;

  @override
  Widget build(BuildContext context) {
    final masuk = transaksi.isMasuk;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => DetailTransaksiScreen(transaksi: transaksi),
          ),
        ),
        leading: CircleAvatar(
          backgroundColor: (masuk ? AppColors.masuk : AppColors.keluar)
              .withValues(alpha: 0.15),
          child: Icon(
            masuk ? Icons.arrow_downward : Icons.arrow_upward,
            color: masuk ? AppColors.masuk : AppColors.keluar,
          ),
        ),
        title: Text(
          transaksi.judul,
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          '${kas.namaKategori(transaksi.kategoriId)} • '
          '${formatTanggal(transaksi.tanggal)}',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        trailing: Text(
          '${masuk ? '+' : '-'}${formatRupiah(transaksi.nominalRupiah)}',
          style: TextStyle(
            color: masuk ? AppColors.masuk : AppColors.keluar,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _BarisTransaksi extends StatelessWidget {
  const _BarisTransaksi({required this.transaksi, required this.kas});

  final TransaksiKas transaksi;
  final KasProvider kas;

  @override
  Widget build(BuildContext context) =>
      BarisTransaksi(transaksi: transaksi, kas: kas);
}
