# KasCinema Sutha

Aplikasi kas offline untuk UKM Cinema Sutha — membantu bendahara mencatat
pemasukan (iuran anggota, penjualan tiket/event, sponsorship) dan pengeluaran
(produksi film, sewa alat, konsumsi, transportasi, promosi), memantau saldo,
mencari riwayat, dan merekap kas per kategori, langsung dari HP Android.

> **Status: Day 1 dari 4 hari** (pendaftaran tema + rancangan + pondasi aplikasi).
> Form CRUD penuh dikerjakan Day 2; pencarian/filter, laporan, screenshot,
> APK release, laporan PDF, dan video menyusul sesuai rencana di
> [`docs/03_rencana_4_hari_dan_pengujian.md`](docs/03_rencana_4_hari_dan_pengujian.md).

## Identitas

| Komponen | Isi |
|---|---|
| Nama | `[isi nama mahasiswa]` |
| NIM | `[isi NIM]` |
| Judul aplikasi | KasCinema Sutha |
| Tema | Aplikasi kas untuk UKM Cinema Sutha |

## Fitur

**Sudah berjalan di Day 1**

- Kerangka navigasi 4 tab: Beranda, Transaksi, Laporan, Kategori.
- Dashboard saldo kas + total pemasukan/pengeluaran (dihitung dari data).
- Penyimpanan data lokal persisten (JSON di `SharedPreferences`), tanpa backend.
- Keadaan *loading*, *empty* (belum ada transaksi), dan *error* tertangani.
- Model data `TransaksiKas` & `Kategori` dengan serialisasi JSON.

**Direncanakan (Day 2–4)**

- Form tambah/ubah transaksi tervalidasi + hapus transaksi (CRUD).
- Pencarian judul & filter tipe (semua/masuk/keluar).
- Laporan rekap per kategori + grafik batang *(pengayaan)*.
- Minimal 5 screenshot, APK release di GitHub Releases, laporan PDF, video.

## Rancangan

- Pendaftaran tema & masalah yang diselesaikan:
  [`docs/01_pendaftaran_tema.md`](docs/01_pendaftaran_tema.md)
- Wireframe layar, peta navigasi, rancangan data, arsitektur:
  [`docs/02_rancangan.md`](docs/02_rancangan.md)
- Rencana 4 hari & rencana black-box testing:
  [`docs/03_rencana_4_hari_dan_pengujian.md`](docs/03_rencana_4_hari_dan_pengujian.md)

## Screenshot

_Menyusul pada Day 4 — minimal 5 layar utama disimpan di folder
`screenshots/` dan ditampilkan di sini._

## Teknologi

| Teknologi | Versi / keterangan |
|---|---|
| Flutter | 3.50.3 (stable) |
| UI library | `material_ui` (pengganti `flutter/material` yang deprecated di versi ini) |
| Dart | 3.14.3 |
| State management | `provider` ^6.1.6 (`ChangeNotifier`) |
| Penyimpanan lokal | `shared_preferences` ^2.5.6 (JSON) |
| Format Rupiah/tanggal | `intl` ^0.20.3 |
| Lint | `flutter_lints` ^6.0.0 |
| Backend | Tidak ada (offline, satu perangkat) |

## Cara menjalankan

```bash
git clone <tautan-repo>
cd kas_ukm
flutter pub get
flutter run          # atau: flutter run -d <device-android>
flutter analyze      # pastikan tanpa error
flutter test
```

Tidak ada konfigurasi Firebase/API karena aplikasi tidak memakai backend.
Build APK release (Day 4):

```bash
flutter build apk --release
# hasil: build/app/outputs/flutter-apk/app-release.apk
# ganti nama menjadi KasCinemaSutha_<NIM>_v1.0.0.apk sebelum diunggah
```

## Unduhan & video

- APK release: _menyusul Day 4 (GitHub Releases, tag `v1.0.0`)_
- Video penjelasan: _menyusul Day 4_

## Struktur proyek

```
lib/
├── main.dart
├── app/         # tema cinema + MaterialApp
├── models/      # TransaksiKas, Kategori
├── providers/   # KasProvider (state + simpan lokal)
├── screens/     # Beranda, Transaksi, Form, Laporan, Kategori
└── utils/       # format Rupiah & tanggal
docs/            # pendaftaran tema, rancangan, rencana pengujian
screenshots/     # screenshot layar utama (Day 4)
```
