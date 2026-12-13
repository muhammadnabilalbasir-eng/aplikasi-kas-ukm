/// Tipe transaksi kas: uang masuk atau uang keluar.
enum TipeTransaksi { masuk, keluar }

extension TipeTransaksiLabel on TipeTransaksi {
  String get label => switch (this) {
    TipeTransaksi.masuk => 'Masuk',
    TipeTransaksi.keluar => 'Keluar',
  };

  /// Nilai yang disimpan di JSON.
  String get nilaiSimpan => name;

  static TipeTransaksi dariNilaiSimpan(String nilai) =>
      nilai == TipeTransaksi.keluar.name
      ? TipeTransaksi.keluar
      : TipeTransaksi.masuk;
}

/// Satu catatan pemasukan/pengeluaran kas UKM Cinema UINSutha.
class TransaksiKas {
  const TransaksiKas({
    required this.id,
    required this.judul,
    required this.nominalRupiah,
    required this.tipe,
    required this.kategoriId,
    required this.tanggal,
    required this.metode,
    required this.dicatatOleh,
    this.catatan,
  });

  final String id;
  final String judul;

  /// Nominal selalu positif (integer rupiah); tanda +/− mengikuti [tipe].
  final int nominalRupiah;
  final TipeTransaksi tipe;
  final String kategoriId;
  final DateTime tanggal;
  final String metode;
  final String dicatatOleh;
  final String? catatan;

  bool get isMasuk => tipe == TipeTransaksi.masuk;

  /// Nominal bertanda: positif untuk masuk, negatif untuk keluar.
  int get nominalBertanda => isMasuk ? nominalRupiah : -nominalRupiah;

  TransaksiKas copyWith({
    String? judul,
    int? nominalRupiah,
    TipeTransaksi? tipe,
    String? kategoriId,
    DateTime? tanggal,
    String? metode,
    String? dicatatOleh,
    String? catatan,
  }) {
    return TransaksiKas(
      id: id,
      judul: judul ?? this.judul,
      nominalRupiah: nominalRupiah ?? this.nominalRupiah,
      tipe: tipe ?? this.tipe,
      kategoriId: kategoriId ?? this.kategoriId,
      tanggal: tanggal ?? this.tanggal,
      metode: metode ?? this.metode,
      dicatatOleh: dicatatOleh ?? this.dicatatOleh,
      catatan: catatan ?? this.catatan,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'judul': judul,
    'nominalRupiah': nominalRupiah,
    'tipe': tipe.nilaiSimpan,
    'kategoriId': kategoriId,
    'tanggal': tanggal.toIso8601String(),
    'metode': metode,
    'dicatatOleh': dicatatOleh,
    'catatan': catatan,
  };

  factory TransaksiKas.fromJson(Map<String, dynamic> json) {
    return TransaksiKas(
      id: json['id'] as String,
      judul: json['judul'] as String? ?? '',
      nominalRupiah: (json['nominalRupiah'] as num?)?.toInt() ?? 0,
      tipe: TipeTransaksiLabel.dariNilaiSimpan(
        json['tipe'] as String? ?? 'masuk',
      ),
      kategoriId: json['kategoriId'] as String? ?? '',
      tanggal:
          DateTime.tryParse(json['tanggal'] as String? ?? '') ?? DateTime.now(),
      metode: json['metode'] as String? ?? 'Tunai',
      dicatatOleh: json['dicatatOleh'] as String? ?? 'Bendahara',
      catatan: json['catatan'] as String?,
    );
  }
}

/// Pilihan filter tipe di daftar transaksi.
enum FilterTipe { semua, masuk, keluar }
