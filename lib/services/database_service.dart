import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
// Import sqflite dipertahankan: di Android factory database-native
// berasal dari paket ini, sedangkan sqflite_common_ffi hanya dipakai
// untuk desktop/test (lihat siapkanFactoryDesktop).
// ignore: unnecessary_import
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/kategori.dart';
import '../models/transaksi_kas.dart';

/// Penyimpanan lokal aplikasi kas dengan SQLite (paket `sqflite`).
///
/// Database: `kas_cinema_sutha.db`, versi 1, dengan dua tabel:
/// `kategori` dan `transaksi`. Semua operasi CRUD transaksi dan kategori
/// melewati kelas ini; `KasProvider` tidak mengakses database secara
/// langsung.
class DatabaseService {
  DatabaseService._();

  /// Di Android/iOS, `sqflite` memakai plugin native bawaan.
  /// Di desktop (Linux/Windows/macOS) dan saat `flutter test`, plugin
  /// native tidak tersedia sehingga database dijalankan lewat FFI
  /// (`sqflite_common_ffi`). Panggil sekali sebelum `runApp`/test.
  static void siapkanFactoryDesktop() {
    final platform = defaultTargetPlatform;
    if (platform == TargetPlatform.linux ||
        platform == TargetPlatform.windows ||
        platform == TargetPlatform.macOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    final jalurDb = p.join(await getDatabasesPath(), 'kas_cinema_sutha.db');
    _database = await openDatabase(
      jalurDb,
      version: 1,
      onCreate: _buatTabel,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
    return _database!;
  }

  static Future<void> _buatTabel(Database db, int version) async {
    await db.execute('''
      CREATE TABLE kategori (
        id TEXT PRIMARY KEY,
        nama TEXT NOT NULL,
        tipe TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE transaksi (
        id TEXT PRIMARY KEY,
        judul TEXT NOT NULL,
        nominalRupiah INTEGER NOT NULL,
        tipe TEXT NOT NULL,
        kategoriId TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        metode TEXT NOT NULL,
        dicatatOleh TEXT NOT NULL,
        catatan TEXT,
        FOREIGN KEY (kategoriId) REFERENCES kategori(id)
      )
    ''');
  }

  // ---- Transaksi ----

  static Future<List<TransaksiKas>> ambilSemuaTransaksi() async {
    final db = await database;
    final baris = await db.query('transaksi', orderBy: 'tanggal DESC');
    return baris.map(_transaksiDariBaris).toList();
  }

  static Future<void> tambahTransaksi(TransaksiKas transaksi) async {
    final db = await database;
    await db.insert('transaksi', _barisDariTransaksi(transaksi));
  }

  /// Mengubah satu baris; mengembalikan jumlah baris yang terpengaruh.
  static Future<int> perbaruiTransaksi(TransaksiKas transaksi) async {
    final db = await database;
    return db.update(
      'transaksi',
      _barisDariTransaksi(transaksi),
      where: 'id = ?',
      whereArgs: [transaksi.id],
    );
  }

  /// Menghapus satu baris; mengembalikan jumlah baris yang terpengaruh.
  static Future<int> hapusTransaksi(String id) async {
    final db = await database;
    return db.delete('transaksi', where: 'id = ?', whereArgs: [id]);
  }

  // ---- Kategori ----

  static Future<List<Kategori>> ambilSemuaKategori() async {
    final db = await database;
    final baris = await db.query('kategori', orderBy: 'nama ASC');
    return baris.map(_kategoriDariBaris).toList();
  }

  static Future<void> tambahKategori(Kategori kategori) async {
    final db = await database;
    await db.insert('kategori', _barisDariKategori(kategori));
  }

  // ---- Pemetaan baris <-> model ----

  static Map<String, Object?> _barisDariTransaksi(TransaksiKas t) => {
    'id': t.id,
    'judul': t.judul,
    'nominalRupiah': t.nominalRupiah,
    'tipe': t.tipe.nilaiSimpan,
    'kategoriId': t.kategoriId,
    'tanggal': t.tanggal.toIso8601String(),
    'metode': t.metode,
    'dicatatOleh': t.dicatatOleh,
    'catatan': t.catatan,
  };

  static TransaksiKas _transaksiDariBaris(Map<String, Object?> baris) {
    return TransaksiKas.fromJson({
      'id': baris['id'],
      'judul': baris['judul'],
      'nominalRupiah': baris['nominalRupiah'],
      'tipe': baris['tipe'],
      'kategoriId': baris['kategoriId'],
      'tanggal': baris['tanggal'],
      'metode': baris['metode'],
      'dicatatOleh': baris['dicatatOleh'],
      'catatan': baris['catatan'],
    });
  }

  static Map<String, Object?> _barisDariKategori(Kategori k) => {
    'id': k.id,
    'nama': k.nama,
    'tipe': k.tipe.nilaiSimpan,
  };

  static Kategori _kategoriDariBaris(Map<String, Object?> baris) {
    return Kategori.fromJson({
      'id': baris['id'],
      'nama': baris['nama'],
      'tipe': baris['tipe'],
    });
  }
}
