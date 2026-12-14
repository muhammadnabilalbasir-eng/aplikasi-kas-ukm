import 'package:flutter/foundation.dart';

import '../models/kategori.dart';
import '../models/transaksi_kas.dart';
import '../services/database_service.dart';

/// State pusat aplikasi kas.
///
/// Semua layar membaca data dari sini (lewat `Consumer`/`context.watch`)
/// dan menulis data lewat metode di kelas ini. Setiap perubahan ditulis
/// ke database SQLite lokal (`DatabaseService`) agar tetap ada setelah
/// aplikasi ditutup (penyimpanan lokal, tanpa backend).
class KasProvider extends ChangeNotifier {
  List<TransaksiKas> _transaksi = [];
  List<Kategori> _kategori = List.of(Kategori.bawaan);

  bool isLoading = false;
  String? errorMessage;

  String kataKunci = '';
  FilterTipe filterTipe = FilterTipe.semua;

  List<TransaksiKas> get transaksi => List.unmodifiable(_transaksi);
  List<Kategori> get kategori => List.unmodifiable(_kategori);

  // ---- Hitungan ringkasan (saldo dihitung, bukan disimpan) ----

  int get totalMasuk => _transaksi
      .where((t) => t.isMasuk)
      .fold(0, (total, t) => total + t.nominalRupiah);

  int get totalKeluar => _transaksi
      .where((t) => !t.isMasuk)
      .fold(0, (total, t) => total + t.nominalRupiah);

  int get saldo => totalMasuk - totalKeluar;

  /// Transaksi terurut terbaru dulu (untuk Beranda & daftar).
  List<TransaksiKas> get transaksiTerbaru {
    final salinan = List<TransaksiKas>.of(_transaksi);
    salinan.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return salinan;
  }

  /// Daftar setelah pencarian judul + filter tipe diterapkan.
  List<TransaksiKas> get transaksiTersaring {
    var hasil = transaksiTerbaru;
    if (filterTipe == FilterTipe.masuk) {
      hasil = hasil.where((t) => t.isMasuk).toList();
    } else if (filterTipe == FilterTipe.keluar) {
      hasil = hasil.where((t) => !t.isMasuk).toList();
    }
    final kunci = kataKunci.trim().toLowerCase();
    if (kunci.isNotEmpty) {
      hasil = hasil
          .where((t) => t.judul.toLowerCase().contains(kunci))
          .toList();
    }
    return hasil;
  }

  /// Kategori berdasarkan tipe (untuk dropdown di form — Day 2).
  List<Kategori> kategoriUntuk(TipeTransaksi tipe) =>
      _kategori.where((k) => k.tipe == tipe).toList();

  /// Nama kategori untuk satu transaksi; aman bila kategori sudah dihapus.
  String namaKategori(String kategoriId) {
    for (final k in _kategori) {
      if (k.id == kategoriId) return k.nama;
    }
    return '(Kategori terhapus)';
  }

  // ---- Muat dari SQLite ----

  /// Membaca data dari database. Dipanggil sekali saat aplikasi dibuka.
  ///
  /// Bila tabel kategori masih kosong (pertama kali install), kategori
  /// bawaan UKM cinema dimasukkan sebagai data awal (seed).
  Future<void> muatData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final kategoriDb = await DatabaseService.ambilSemuaKategori();
      if (kategoriDb.isEmpty) {
        for (final k in Kategori.bawaan) {
          await DatabaseService.tambahKategori(k);
        }
        _kategori = List.of(Kategori.bawaan);
      } else {
        _kategori = kategoriDb;
      }
      _transaksi = await DatabaseService.ambilSemuaTransaksi();
    } catch (e, tumpukan) {
      // Dicetak agar penyebab asli terlihat di console saat debug;
      // pengguna hanya melihat pesan ramah di banner.
      debugPrint('Gagal memuat data kas dari SQLite: $e\n$tumpukan');
      errorMessage = 'Gagal memuat data kas. Coba lagi ya.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // ---- Perubahan data (dipakai form Day 2; logika disiapkan Day 1) ----
  // Pola: tulis ke SQLite dulu, berhasil baru daftar di memori diubah.
  // Bila database gagal, daftar di memori tidak berubah dan UI diberi tahu.

  /// Menambah transaksi baru. Mengembalikan false bila gagal menyimpan.
  Future<bool> tambahTransaksi(TransaksiKas transaksiBaru) async {
    try {
      await DatabaseService.tambahTransaksi(transaksiBaru);
      _transaksi.add(transaksiBaru);
      notifyListeners();
      return true;
    } catch (e, tumpukan) {
      debugPrint('Gagal menyimpan transaksi ke SQLite: $e\n$tumpukan');
      errorMessage = 'Gagal menyimpan transaksi.';
      notifyListeners();
      return false;
    }
  }

  /// Mengubah transaksi yang ada berdasarkan [TransaksiKas.id].
  Future<bool> perbaruiTransaksi(TransaksiKas perubahan) async {
    final indeks = _transaksi.indexWhere((t) => t.id == perubahan.id);
    if (indeks < 0) return false;
    try {
      final terpengaruh = await DatabaseService.perbaruiTransaksi(perubahan);
      if (terpengaruh == 0) return false;
      _transaksi[indeks] = perubahan;
      notifyListeners();
      return true;
    } catch (_) {
      errorMessage = 'Gagal menyimpan perubahan.';
      notifyListeners();
      return false;
    }
  }

  /// Menghapus transaksi berdasarkan id.
  Future<bool> hapusTransaksi(String id) async {
    final indeks = _transaksi.indexWhere((t) => t.id == id);
    if (indeks < 0) return false;
    try {
      final terpengaruh = await DatabaseService.hapusTransaksi(id);
      if (terpengaruh == 0) return false;
      _transaksi.removeAt(indeks);
      notifyListeners();
      return true;
    } catch (_) {
      errorMessage = 'Gagal menghapus transaksi.';
      notifyListeners();
      return false;
    }
  }

  /// Menambah kategori baru ke SQLite dan ke daftar di memori.
  Future<bool> tambahKategoriBaru(Kategori kategoriBaru) async {
    try {
      await DatabaseService.tambahKategori(kategoriBaru);
      _kategori.add(kategoriBaru);
      notifyListeners();
      return true;
    } catch (_) {
      errorMessage = 'Gagal menyimpan kategori.';
      notifyListeners();
      return false;
    }
  }

  void setKataKunci(String nilai) {
    kataKunci = nilai;
    notifyListeners();
  }

  void setFilterTipe(FilterTipe nilai) {
    filterTipe = nilai;
    notifyListeners();
  }

  /// Membuat transaksi baru dengan id unik (dipakai form Day 2).
  static String buatIdBaru() =>
      DateTime.now().microsecondsSinceEpoch.toString();
}
