# KasCinema Sutha

Aplikasi kas offline untuk UKM Cinema Sutha — membantu bendahara mencatat
pemasukan (iuran anggota, penjualan tiket/event, sponsorship) dan pengeluaran
(produksi film, sewa alat, konsumsi, transportasi, promosi), memantau saldo,
dan melihat ringkasan kas langsung dari HP Android.

| Komponen | Isi |
|---|---|
| Judul aplikasi | KasCinema Sutha |
| Tema | Aplikasi kas untuk UKM Cinema Sutha |

## Kemajuan

- [x] Pendaftaran tema dan rancangan aplikasi
- [x] Struktur folder proyek yang rapi
- [x] Tema warna teal–cyan mengikuti logo Cinema UINSutha
- [x] Model data `TransaksiKas` dan `Kategori`
- [x] `KasProvider` dengan penyimpanan lokal SQLite (`sqflite`)
- [x] Navigasi 4 tab: Beranda, Transaksi, Laporan, Kategori
- [x] Form tambah transaksi dengan validasi (judul, nominal > 0, kategori, tanggal, metode)
- [x] Detail transaksi dengan ubah dan hapus (hapus meminta konfirmasi)
- [x] Tambah kategori baru dari tab Kategori
- [x] Pencarian judul dan filter tipe (semua/masuk/keluar) di tab Transaksi
- [x] Laporan rekap per kategori dengan grafik batang
- [x] Ikon aplikasi diganti (teal-cyan)
- [x] Dashboard saldo kas, total pemasukan, dan total pengeluaran
- [x] Daftar kategori pemasukan dan pengeluaran khas UKM cinema
- [x] Keadaan *loading*, *empty*, dan *error* yang tertangani
- [x] Nama aplikasi Android: KasCinema Sutha
- [x] `flutter analyze` tanpa error
- [x] `flutter test` lulus

## Fitur yang sudah berjalan

- Dashboard saldo kas yang dihitung otomatis dari data transaksi.
- Ringkasan pemasukan dan pengeluaran per total.
- Daftar transaksi terbaru dan daftar kategori dari penyimpanan lokal.
- Tambah, ubah, dan hapus transaksi lewat form tervalidasi dan layar detail.
- Tambah kategori baru (masuk/keluar) dari tab Kategori.
- Cari transaksi berdasarkan judul dan saring menurut tipe masuk/keluar.
- Tab Laporan menampilkan ringkasan total kas serta rekap dan grafik batang per kategori.

## Teknologi

| Teknologi | Versi / keterangan |
|---|---|
| Flutter | 3.50.3 (stable) |
| Dart | 3.14.3 |
| UI library | `material_ui` |
| State management | `provider` ^6.1.6 (`ChangeNotifier`) |
| Penyimpanan lokal | `sqflite` ^2.4.6 (SQLite) + `path` ^1.9.1 |
| Format Rupiah/tanggal | `intl` ^0.20.3 |
| Lint | `flutter_lints` ^6.0.0 |

## Cara menjalankan

```bash
git clone <tautan-repo>
cd kas_ukm
flutter pub get
flutter run
flutter analyze
flutter test
```

## Struktur proyek

```
lib/
├── main.dart
├── app/         # tema teal-cyan + MaterialApp
├── models/      # TransaksiKas, Kategori
├── providers/   # KasProvider (state + simpan lokal)
├── services/    # DatabaseService (SQLite)
├── screens/     # Beranda, Transaksi, Form, Laporan, Kategori
└── utils/       # format Rupiah & tanggal
```
