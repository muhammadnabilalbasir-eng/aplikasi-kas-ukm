import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/kategori.dart';
import '../models/transaksi_kas.dart';

/// State pusat aplikasi kas.
///
/// Semua layar membaca data dari sini (lewat `Consumer`/`context.watch`)
/// dan menulis data lewat metode di kelas ini. Setiap perubahan langsung
/// disimpan ke `SharedPreferences` sebagai JSON agar tetap ada setelah
/// aplikasi ditutup (penyimpanan lokal, tanpa backend).
class KasProvider extends ChangeNotifier {
  static const String _kunciTransaksi = 'transaksi_kas_v1';
  static const String _kunciKategori = 'kategori_v1';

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

  // ---- Muat & simpan ----

  /// Membaca data tersimpan. Dipanggil sekali saat aplikasi dibuka.
  Future<void> muatData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();

      final teksKategori = prefs.getString(_kunciKategori);
      if (teksKategori != null) {
        final daftar = (jsonDecode(teksKategori) as List)
            .map((e) => Kategori.fromJson(e as Map<String, dynamic>))
            .toList();
        if (daftar.isNotEmpty) _kategori = daftar;
      } else {
        await _simpanKategori(prefs, _kategori);
      }

      final teksTransaksi = prefs.getString(_kunciTransaksi);
      if (teksTransaksi != null) {
        _transaksi = (jsonDecode(teksTransaksi) as List)
            .map((e) => TransaksiKas.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {
      errorMessage = 'Gagal memuat data kas. Coba lagi ya.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _simpan() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kunciTransaksi,
      jsonEncode(_transaksi.map((t) => t.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> _simpanKategori(
    SharedPreferences prefs,
    List<Kategori> daftar,
  ) async {
    await prefs.setString(
      _kunciKategori,
      jsonEncode(daftar.map((k) => k.toJson()).toList()),
    );
  }

  // ---- Perubahan data (dipakai form Day 2; logika disiapkan Day 1) ----

  /// Menambah transaksi baru. Mengembalikan false bila gagal menyimpan.
  Future<bool> tambahTransaksi(TransaksiKas transaksiBaru) async {
    _transaksi.add(transaksiBaru);
    try {
      await _simpan();
      return true;
    } catch (_) {
      _transaksi.remove(transaksiBaru);
      errorMessage = 'Gagal menyimpan transaksi.';
      notifyListeners();
      return false;
    }
  }

  /// Mengubah transaksi yang ada berdasarkan [TransaksiKas.id].
  Future<bool> perbaruiTransaksi(TransaksiKas perubahan) async {
    final indeks = _transaksi.indexWhere((t) => t.id == perubahan.id);
    if (indeks < 0) return false;
    final lama = _transaksi[indeks];
    _transaksi[indeks] = perubahan;
    try {
      await _simpan();
      return true;
    } catch (_) {
      _transaksi[indeks] = lama;
      errorMessage = 'Gagal menyimpan perubahan.';
      notifyListeners();
      return false;
    }
  }

  /// Menghapus transaksi berdasarkan id.
  Future<bool> hapusTransaksi(String id) async {
    final indeks = _transaksi.indexWhere((t) => t.id == id);
    if (indeks < 0) return false;
    final terhapus = _transaksi.removeAt(indeks);
    try {
      await _simpan();
      return true;
    } catch (_) {
      _transaksi.insert(indeks, terhapus);
      errorMessage = 'Gagal menghapus transaksi.';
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
