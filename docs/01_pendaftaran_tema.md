# Pendaftaran Tema — Proyek Aplikasi Mobile

> **Tahap 1 (Pendaftaran tema).** Isi bagian bertanda `[isi]` sebelum dikirim ke dosen.

| Komponen | Isi |
|---|---|
| Nama mahasiswa | `[isi nama lengkap]` |
| NIM | `[isi NIM]` |
| Judul aplikasi | **KasCinema Sutha** |
| Tema | Aplikasi kas (pencatatan keuangan) untuk UKM Cinema Sutha |
| Tanggal pendaftaran (Day 1) | 11 Desember 2026 |

## Masalah yang diselesaikan

Kas UKM Cinema Sutha masih dicatat secara manual (buku/catatan dan chat),
sehingga menimbulkan masalah nyata berikut:

1. **Saldo tidak diketahui pasti.** Bendahara harus menghitung ulang setiap
   ada pemasukan iuran atau pengeluaran produksi; rawan salah hitung.
2. **Sulit mencari riwayat.** Transaksi berminggu-minggu lalu tenggelam di
   chat/buku sehingga tidak bisa ditelusuri untuk audit sederhana.
3. **Rekap acara lambat.** Setelah pemutaran/produksi, laporan pemasukan
   (tiket, iuran, sponsor) dan pengeluaran (sewa alat, konsumsi, transportasi,
   promosi) harus disusun ulang satu per satu.
4. **Kurang transparan.** Anggota sulit melihat penggunaan kas organisasi.

## Solusi

Aplikasi mobile **KasCinema Sutha** membantu bendahara UKM Cinema Sutha
mencatat, mencari, dan merekap pemasukan/pengeluaran organisasi **secara
offline di HP Android**, dengan ringkasan saldo yang langsung terlihat.

## Empat fitur utama

1. **Dashboard saldo kas** — saldo saat ini serta total pemasukan dan
   pengeluaran ditampilkan sekilas di layar Beranda.
2. **Pencatatan transaksi masuk/keluar per kategori** — form tervalidasi
   (judul, nominal > 0, tipe, kategori, tanggal, metode pembayaran, catatan)
   dengan kategori khas UKM cinema: iuran anggota, penjualan tiket, sponsor,
   produksi film, sewa alat, konsumsi, transportasi, promosi.
3. **Riwayat transaksi dengan pencarian & filter** — daftar transaksi dapat
   dicari berdasarkan judul dan difilter menurut tipe (masuk/keluar).
4. **Rekap laporan per periode & kategori** *(pengayaan)* — ringkasan total
   per kategori disertai grafik batang sederhana untuk bahan laporan ke
   pembina/anggota.

## Batasan ruang lingkup (sengaja, agar selesai dalam 4 hari)

- Tanpa backend/Firebase: data disimpan lokal di perangkat
  (`SharedPreferences`, format JSON) — cukup untuk satu bendahara, tanpa
  biaya server, dan bisa berjalan offline.
- Tanpa login akun: HP bendahara adalah perangkat tepercaya; akun uji tidak
  diperlukan (akan dicatat di laporan bila berubah).
- Tanpa sinkronisasi multi-perangkat.
