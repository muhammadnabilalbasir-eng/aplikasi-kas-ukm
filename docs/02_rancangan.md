# Rancangan Aplikasi KasCinema Sutha — Day 1

Dokumen ini adalah luaran **Tahap 2 (Rancangan)**: rancangan fitur, wireframe
layar, peta navigasi, rancangan data, dan arsitektur kode. CRUD penuh dan form
dikonstruksi pada Day 2 (Kemajuan 50%).

## 1. Pengguna dan kebutuhan

| Aktor | Kebutuhan utama |
|---|---|
| Bendahara (utama) | Catat transaksi masuk/keluar, lihat saldo, cari riwayat, buat rekap |
| Ketua UKM | Pantau saldo & rekap pengeluaran dari HP bendahara saat rapat |
| Anggota | Melihat ringkasan kas secara transparan bila diminta |

Kebutuhan inti (wajib tampil, sesuai materi semester): navigasi antarlayar,
form tervalidasi, pengelolaan state, penyimpanan data persisten, daftar/list,
pencarian/filter, dan tampilan keadaan *loading/empty/error*.

## 2. Daftar fitur

### Wajib (inti)

1. Dashboard: saldo, total masuk, total keluar, transaksi terbaru.
2. Tambah / ubah / hapus transaksi (form tervalidasi).
3. Kategori pemasukan & pengeluaran (bawaan UKM cinema + dapat dikelola).
4. Daftar riwayat + pencarian judul + filter tipe (semua/masuk/keluar).
5. Penyimpanan lokal persisten (tetap ada setelah aplikasi ditutup).
6. Keadaan *loading*, *empty* (belum ada data), dan *error* (gagal muat/simpan)
   yang tertangani.

### Pengayaan (≥ 1 butir untuk skor maksimal)

- Rekap per kategori dengan grafik batang sederhana di tab Laporan.

## 3. Peta navigasi

```mermaid
flowchart TD
    A["HomeShell<br/>NavigationBar 4 tab"] --> B["Beranda<br/>(saldo + terbaru)"]
    A --> C["Transaksi<br/>(list, cari, filter)"]
    A --> D["Laporan<br/>(rekap per kategori)"]
    A --> E["Kategori<br/>(daftar kategori)"]
    B --> F["Form Transaksi<br/>(tambah / ubah)"]
    C --> F
    C --> G["Detail Transaksi<br/>(ubah / hapus)"]
    F -->|simpan valid| C
    G -->|ubah| F
```

Aturan navigasi: tab bawah (`NavigationBar`) untuk 4 layar utama; form dan
detail dibuka dengan `Navigator.push` dari Beranda/Transaksi, dan kembali
dengan `pop` setelah simpan/ubah/hapus berhasil.

## 4. Wireframe layar (sketsa teks)

### 4.1 Beranda (Dashboard)

```
┌──────────────────────────────┐
│ KasCinema Sutha              │
│ ┌──────────────────────────┐ │
│ │ SALDO KAS                │ │
│ │ Rp 1.250.000             │ │
│ │ Masuk  Rp 2.000.000      │ │
│ │ Keluar   Rp   750.000    │ │
│ └──────────────────────────┘ │
│ Transaksi Terbaru            │
│ ↓ Iuran Anggota    +Rp50.000 │
│ ↑ Sewa kamera      -Rp200.000│
│ ↑ Konsumsi         -Rp75.000 │
│ [ + Tambah Transaksi ]       │
├──────────────────────────────┤
│ 🏠Beranda 🎬Transaksi 📊Lap.      │
└──────────────────────────────┘
```

### 4.2 Daftar Transaksi

```
┌──────────────────────────────┐
│ Transaksi                    │
│ [🔍 Cari judul…        ]     │
│ (Semua) (Masuk) (Keluar)     │
│ ↓ Iuran Anggota    +Rp50.000 │
│   Transfer • 10 Des 2026     │
│ ↑ Sewa kamera      -Rp200.000│
│   Tunai • 9 Des 2026         │
│        ( + FAB )             │
├──────────────────────────────┤
│ 🏠Beranda 🎬Transaksi 📊Lap.      │
└──────────────────────────────┘
```

### 4.3 Form Tambah/Ubah Transaksi

```
┌──────────────────────────────┐
│ ← Tambah Transaksi           │
│ Judul*            [________] │
│ Nominal (Rp)*     [________] │  validasi: wajib, angka, > 0
│ Tipe*   (○ Masuk)(○ Keluar)  │
│ Kategori*         [dropdown] │  mengikuti tipe terpilih
│ Tanggal*          [📅______] │
│ Metode*           [dropdown] │ Tunai/Transfer/E-Wallet
│ Catatan           [________] │
│ [       SIMPAN       ]       │
└──────────────────────────────┘
```

### 4.4 Laporan (pengayaan)

```
┌──────────────────────────────┐
│ Laporan                      │
│ Periode: Bulan ini           │
│ Pemasukan per kategori       │
│ Iuran        ██████ Rp500rb  │
│ Tiket        ████   Rp350rb  │
│ Pengeluaran per kategori     │
│ Produksi     █████  Rp400rb  │
│ Sewa alat    ██     Rp150rb  │
└──────────────────────────────┘
```

### 4.5 Kategori

```
┌──────────────────────────────┐
│ Kategori                     │
│ Pemasukan                    │
│  • Iuran Anggota             │
│  • Penjualan Tiket / Event   │
│  • Sponsorship               │
│ Pengeluaran                  │
│  • Produksi Film             │
│  • Sewa Alat                 │
│  • Konsumsi / Transportasi   │
└──────────────────────────────┘
```

## 5. Rancangan data

Tidak ada backend. Data disimpan di **database SQLite lokal** (paket
`sqflite`, file `kas_cinema_sutha.db`) dengan dua tabel sesuai ERD di bawah:
`kategori` dan `transaksi` (dengan *foreign key* `kategoriId`). Seluruh
akses database melewati satu kelas `DatabaseService`. Alasan: offline,
tanpa biaya, terstruktur (bisa di-query), dan cukup untuk satu perangkat
bendahara.

```mermaid
erDiagram
    KATEGORI ||--o{ TRANSAKSI : "dipakai oleh"
    KATEGORI {
        string id PK
        string nama
        string tipe "masuk | keluar"
    }
    TRANSAKSI {
        string id PK
        string judul
        int nominalRupiah
        string tipe "masuk | keluar"
        string kategoriId FK
        date tanggal
        string metode "Tunai | Transfer | E-Wallet"
        string dicatatOleh
        string catatan
    }
```

### Kamus data

**TransaksiKas**

| Field | Tipe | Aturan |
|---|---|---|
| `id` | String | Unik; dibuat dari `DateTime.now().microsecondsSinceEpoch` saat tambah |
| `judul` | String | Wajib, tidak kosong (validasi form) |
| `nominalRupiah` | int | Wajib, > 0 (integer rupiah, menghindari galat floating-point) |
| `tipe` | enum | `masuk` / `keluar` |
| `kategoriId` | String | Harus ada di daftar `Kategori` dengan `tipe` sama |
| `tanggal` | DateTime | Tanggal transaksi (dari pemilih tanggal) |
| `metode` | String | `Tunai`, `Transfer`, atau `E-Wallet` |
| `dicatatOleh` | String | Nama pencatat (diisi dari form; default "Bendahara") |
| `catatan` | String? | Opsional |

**Kategori**: `id` (String unik), `nama` (String wajib), `tipe`
(masuk/keluar). Kategori bawaan bersifat *seed* awal saat data pertama kali
dimuat.

Saldo dihitung, bukan disimpan: `saldo = totalMasuk - totalKeluar` dari
seluruh transaksi (Day 1 sudah dihitung oleh provider).

## 6. Arsitektur & struktur folder

State management: **`Provider` (`ChangeNotifier`)** — satu `KasProvider`
memegang daftar transaksi/kategori, status *loading/error*, kata kunci
pencarian, dan filter; UI membaca lewat `Consumer`/`context.watch` dan
memanggil metode provider untuk mengubah data (tambah/ubah/hapus/muat).
Setiap perubahan data ditulis ke SQLite lewat `DatabaseService`
(pola: tulis ke database dulu — berhasil, baru daftar di memori diubah).

```
lib/
├── main.dart                # titik masuk: siapkan Provider, jalankan app
├── app/
│   ├── app.dart             # MaterialApp + tema + HomeShell
│   └── theme.dart           # tema teal-cyan logo Cinema UINSutha
├── models/
│   ├── transaksi_kas.dart   # model + enum TipeTransaksi + toJson/fromJson
│   └── kategori.dart        # model + kategori bawaan UKM cinema
├── providers/
│   └── kas_provider.dart    # state, hitung saldo, muat/simpan lokal
├── services/
│   └── database_service.dart# SQLite: buat tabel + CRUD transaksi/kategori
├── screens/
│   ├── home_shell.dart      # NavigationBar 4 tab + FAB tambah
│   ├── beranda_screen.dart  # dashboard saldo & transaksi terbaru
│   ├── transaksi_screen.dart# daftar riwayat (Day 2: cari/filter/form)
│   ├── form_transaksi_screen.dart # Day 2: form tervalidasi
│   ├── laporan_screen.dart  # Day 3: rekap + grafik (pengayaan)
│   └── kategori_screen.dart # Day 2/3: daftar kategori
└── utils/
    └── format.dart          # format Rupiah & tanggal (package intl)
```

## 7. Desain visual

Identitas mengikuti logo Cinema UINSutha: teal `#0499AD` dan cyan terang
`#20C7D7` (dengan `#07AFC9` sebagai warna tengah), di atas turunan teal
gelap (`#062E37`, kartu `#0A4250`) agar tetap terbaca seperti suasana ruang
pemutaran film. Merah untuk pengeluaran, hijau untuk pemasukan. Kontras
tinggi, satu aksen dominan (cyan), radius kartu konsisten (16), dan
ikon bawah memakai ikon Material (beranda, kuitansi, bar-chart, kategori).
Keadaan *loading* = indikator lingkaran; *empty* = kartu pesan + tombol
tambah; *error* = spanduk pesan + tombol coba lagi.
