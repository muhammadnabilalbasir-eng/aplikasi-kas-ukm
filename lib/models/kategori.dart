import 'transaksi_kas.dart';

/// Kategori transaksi, misalnya "Iuran Anggota" atau "Sewa Alat".
class Kategori {
  const Kategori({required this.id, required this.nama, required this.tipe});

  final String id;
  final String nama;
  final TipeTransaksi tipe;

  Map<String, dynamic> toJson() => {
    'id': id,
    'nama': nama,
    'tipe': tipe.nilaiSimpan,
  };

  factory Kategori.fromJson(Map<String, dynamic> json) {
    return Kategori(
      id: json['id'] as String,
      nama: json['nama'] as String? ?? '',
      tipe: TipeTransaksiLabel.dariNilaiSimpan(
        json['tipe'] as String? ?? 'masuk',
      ),
    );
  }

  /// Kategori bawaan khas UKM Cinema UINSutha.
  ///
  /// Dipakai sebagai data awal (seed) saat aplikasi pertama kali dibuka;
  /// setelah itu kategori tersimpan di penyimpanan lokal.
  static const List<Kategori> bawaan = [
    Kategori(id: 'iuran', nama: 'Iuran Anggota', tipe: TipeTransaksi.masuk),
    Kategori(
      id: 'tiket_event',
      nama: 'Penjualan Tiket / Event',
      tipe: TipeTransaksi.masuk,
    ),
    Kategori(id: 'sponsor', nama: 'Sponsorship', tipe: TipeTransaksi.masuk),
    Kategori(
      id: 'lainnya_masuk',
      nama: 'Pemasukan Lainnya',
      tipe: TipeTransaksi.masuk,
    ),
    Kategori(id: 'produksi', nama: 'Produksi Film', tipe: TipeTransaksi.keluar),
    Kategori(id: 'sewa_alat', nama: 'Sewa Alat', tipe: TipeTransaksi.keluar),
    Kategori(id: 'konsumsi', nama: 'Konsumsi', tipe: TipeTransaksi.keluar),
    Kategori(
      id: 'transportasi',
      nama: 'Transportasi',
      tipe: TipeTransaksi.keluar,
    ),
    Kategori(id: 'promosi', nama: 'Promosi', tipe: TipeTransaksi.keluar),
    Kategori(
      id: 'lainnya_keluar',
      nama: 'Pengeluaran Lainnya',
      tipe: TipeTransaksi.keluar,
    ),
  ];
}
