// SQLite native untuk Android/iOS dan FFI untuk desktop.
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

// Import sqflite dipertahankan: di Android/iOS factory database-native
// dipasang oleh paket ini (registrant plugin), sedangkan FFI/Web di atas
// hanya dipakai di desktop, test, dan browser.
// ignore: unnecessary_import
import 'package:sqflite/sqflite.dart';

import '../models/kategori.dart';
import '../models/transaksi_kas.dart';

/// Penyimpanan lokal aplikasi kas dengan SQLite.
///
/// Database: kas_cinema_sutha.db
/// Versi: 1
/// Tabel: kategori dan transaksi.
class DatabaseService {
  DatabaseService._();

  /// Menyiapkan factory database sesuai platform — WAJIB dipanggil sekali
  /// sebelum database dibuka (dari `main` dan dari test). Tanpa ini,
  /// `openDatabase` gagal: "Bad state: databaseFactory not initialized".
  ///
  /// - Android/iOS : factory native dipasang plugin `sqflite`.
  /// - Desktop (Linux/Windows/macOS) & test : lewat FFI
  ///   (`sqflite_common_ffi`), karena plugin native tidak tersedia.
  /// - Web (Chrome) : lewat `sqflite_common_ffi_web` (SQLite WASM di
  ///   worker, data di IndexedDB), butuh file `web/sqlite3.wasm` dan
  ///   `web/sqflite_sw.js`.
  static void siapkanDatabase() {
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
      return;
    }
    final platform = defaultTargetPlatform;
    if (platform == TargetPlatform.linux ||
        platform == TargetPlatform.windows ||
        platform == TargetPlatform.macOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  /// Nama lama, dipertahankan sebagai alias.
  static void siapkanFactoryDesktop() => siapkanDatabase();

  static Database? _database;

  /// Membuka database lokal.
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

  /// Membuat tabel database.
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

  // =========================
  // TRANSAKSI
  // =========================

  /// Mengambil seluruh transaksi.
  static Future<List<TransaksiKas>> ambilSemuaTransaksi() async {
    final db = await database;

    final baris = await db.query('transaksi', orderBy: 'tanggal DESC');

    return baris.map(_transaksiDariBaris).toList();
  }

  /// Menambahkan transaksi.
  static Future<void> tambahTransaksi(TransaksiKas transaksi) async {
    final db = await database;

    await db.insert('transaksi', _barisDariTransaksi(transaksi));
  }

  /// Memperbarui transaksi.
  static Future<int> perbaruiTransaksi(TransaksiKas transaksi) async {
    final db = await database;

    return db.update(
      'transaksi',
      _barisDariTransaksi(transaksi),
      where: 'id = ?',
      whereArgs: [transaksi.id],
    );
  }

  /// Menghapus transaksi.
  static Future<int> hapusTransaksi(String id) async {
    final db = await database;

    return db.delete('transaksi', where: 'id = ?', whereArgs: [id]);
  }

  // =========================
  // KATEGORI
  // =========================

  /// Mengambil seluruh kategori.
  static Future<List<Kategori>> ambilSemuaKategori() async {
    final db = await database;

    final baris = await db.query('kategori', orderBy: 'nama ASC');

    return baris.map(_kategoriDariBaris).toList();
  }

  /// Menambahkan kategori.
  static Future<void> tambahKategori(Kategori kategori) async {
    final db = await database;

    await db.insert('kategori', _barisDariKategori(kategori));
  }

  // =========================
  // PEMETAAN TRANSAKSI
  // =========================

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

  // =========================
  // PEMETAAN KATEGORI
  // =========================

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
