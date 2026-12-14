# CineKas

Aplikasi kas offline untuk UKM Cinema UINSutha — membantu bendahara mencatat
pemasukan (iuran anggota, penjualan tiket/event, sponsorship) dan pengeluaran
(produksi film, sewa alat, konsumsi, transportasi, promosi), memantau saldo,
dan melihat ringkasan kas langsung dari HP Android.

| Komponen | Isi |
|---|---|
| Judul aplikasi | CineKas |
| Tema | Aplikasi kas untuk UKM Cinema UINSutha |

## Kemajuan

- [x] Pendaftaran tema dan rancangan aplikasi
- [x] Struktur folder proyek yang rapi
- [x] Tema terang latar putih, warna teal–cyan mengikuti logo Cinema UINSutha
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
- [x] Nama aplikasi Android: CineKas
- [x] `flutter analyze` tanpa error
- [x] `flutter test` lulus (4 pengujian: beranda, validasi form, tambah transaksi, pencarian & filter)
- [x] Pengujian black-box selesai (tabel TC-01 s.d. TC-10 di laporan)
- [x] Screenshot 6 layar utama
- [x] Laporan PDF Bab 1–6 + lampiran

## Fitur yang sudah berjalan

- Dashboard saldo kas yang dihitung otomatis dari data transaksi.
- Ringkasan pemasukan dan pengeluaran per total.
- Daftar transaksi terbaru dan daftar kategori dari penyimpanan lokal.
- Tambah, ubah, dan hapus transaksi lewat form tervalidasi dan layar detail.
- Tambah kategori baru (masuk/keluar) dari tab Kategori.
- Cari transaksi berdasarkan judul dan saring menurut tipe masuk/keluar.
- Tab Laporan menampilkan ringkasan total kas serta rekap dan grafik batang per kategori.

## Screenshot

| Beranda | Transaksi | Detail Transaksi |
|---|---|---|
| <img src="screenshots/01_beranda.png" width="220"> | <img src="screenshots/02_transaksi.png" width="220"> | <img src="screenshots/03_detail_transaksi.png" width="220"> |

| Form Tambah Transaksi | Laporan | Kategori |
|---|---|---|
| <img src="screenshots/04_form_transaksi.png" width="220"> | <img src="screenshots/05_laporan.png" width="220"> | <img src="screenshots/06_kategori.png" width="220"> |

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

Build APK release:

```bash
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
# ganti nama menjadi CineKas_<NIM>_v1.0.0.apk sebelum diunggah ke GitHub Releases
```

## Unduhan & Video

- APK release (GitHub Releases, tag `v1.0.0`): _(tautan diisi setelah file diunggah)_
- Video penjelasan: _(tautan diisi setelah video diunggah)_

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
