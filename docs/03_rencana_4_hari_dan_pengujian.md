# Rencana 4 Hari & Rencana Pengujian — KasCinema Sutha

Rencana ini memetakan tahapan dokumen penugasan ke empat hari pengerjaan
(minimal 10 commit tersebar di ≥ 4 hari berbeda).

| Hari | Tahap dokumen | Fokus | Bukti selesai |
|---|---|---|---|
| **Day 1** (11 Des 2026) | 1. Pendaftaran tema + 2. Rancangan | Dokumen pendaftaran & rancangan (wireframe, peta navigasi, rancangan data), struktur folder, tema, model, provider + penyimpanan lokal, kerangka navigasi 4 tab, *empty/loading/error state* awal | `docs/01`, `docs/02`, aplikasi jalan menampilkan Beranda; `flutter analyze` bersih |
| **Day 2** | 3. Kemajuan 50% | Form tambah/ubah tervalidasi, detail transaksi (ubah/hapus), daftar transaksi berfungsi, kategori | CRUD transaksi berjalan & tersimpan setelah aplikasi ditutup; ditunjukkan ke dosen |
| **Day 3** | 3. Kemajuan 50% (lanjutan) + pengayaan | Pencarian & filter, tab Laporan (rekap per kategori + grafik), poles UI, perbaiki *empty/error state* | Cari/filter dan rekap bekerja; judul aplikasi & ikon diganti |
| **Day 4** | 4. Pengujian & build + 5. Pengumpulan akhir | Black-box testing, 5 screenshot, build APK release & uji di HP Android sungguhan, README lengkap, laporan PDF (Bab 1–6 + lampiran), video 8–12 menit, unggah APK ke GitHub Releases (`v1.0.0`) | Checklist pengumpulan tercentang semua |

## Rencana black-box testing (dikerjakan Day 4, dirancang Day 1)

| ID | Skenario | Data uji | Hasil diharapkan |
|---|---|---|---|
| TC-01 | Tambah transaksi valid | Judul "Iuran", nominal 50000, tipe masuk, kategori Iuran | Transaksi muncul di daftar; saldo bertambah 50000 |
| TC-02 | Simpan form kosong | Semua field kosong | Validasi menolak; pesan error di field wajib; tidak ada data tersimpan |
| TC-03 | Nominal nol/negatif/teks | 0, -1000, "abc" | Validasi menolak nominal |
| TC-04 | Ubah transaksi | Ubah nominal transaksi TC-01 menjadi 75000 | Saldo & daftar terbarui |
| TC-05 | Hapus transaksi | Hapus transaksi, konfirmasi dialog | Transaksi hilang; saldo kembali |
| TC-06 | Pencarian | Kata kunci "sewa" | Hanya transaksi berisi "sewa" yang tampil |
| TC-07 | Filter tipe | Pilih filter "Keluar" | Hanya pengeluaran yang tampil |
| TC-08 | Persistensi | Tutup & buka ulang aplikasi | Data tetap ada |
| TC-09 | Keadaan kosong | Data kosong (baru install) | Tampil *empty state*, bukan layar kosong membingungkan |
| TC-10 | Laporan | Ada transaksi masuk & keluar beberapa kategori | Total per kategori benar; grafik tampil |

Perangkat uji (isi Day 4): satu HP Android sungguhan — catat merek, tipe,
dan versi Android; nama file APK akhir
`KasCinemaSutha_<NIM>_v1.0.0.apk`. Akun uji: tidak ada login pada ruang
lingkup ini (lihat `docs/01`).

## Checklist pengumpulan (dari dokumen penugasan)

- [ ] Repositori GitHub publik, bisa dibuka dari jendela incognito
- [ ] ≥ 10 commit di ≥ 4 hari berbeda
- [x] Day 1: README awal, rancangan, dan pondasi aplikasi *(sisanya Day 4)*
- [ ] `flutter analyze` tanpa error
- [ ] Nama & ikon aplikasi diganti; APK release di GitHub Releases + diuji di HP
- [ ] ≥ 5 screenshot di folder `screenshots/` ditampilkan di README
- [ ] Laporan PDF sesuai sistematika (+ catatan pemakaian AI di lampiran)
- [ ] Video 8–12 menit, wajah tampil, tautan terbuka tanpa izin akses
