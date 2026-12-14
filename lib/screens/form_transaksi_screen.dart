import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app/theme.dart';
import '../models/transaksi_kas.dart';
import '../providers/kas_provider.dart';
import '../utils/format.dart';

/// Form tambah transaksi (transaksiAwal == null) atau ubah transaksi.
///
/// Semua field wajib divalidasi lewat [Form]: judul tidak kosong, nominal
/// harus angka > 0, kategori mengikuti tipe terpilih, nama pencatat wajib.
/// Hasil simpan ditulis ke SQLite lewat [KasProvider]; bila berhasil layar
/// ditutup dengan nilai `true`.
class FormTransaksiScreen extends StatefulWidget {
  const FormTransaksiScreen({super.key, this.transaksiAwal});

  final TransaksiKas? transaksiAwal;

  @override
  State<FormTransaksiScreen> createState() => _FormTransaksiScreenState();
}

class _FormTransaksiScreenState extends State<FormTransaksiScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _judul = TextEditingController();
  final TextEditingController _nominal = TextEditingController();
  final TextEditingController _dicatatOleh = TextEditingController();
  final TextEditingController _catatan = TextEditingController();

  late TipeTransaksi _tipe;
  late DateTime _tanggal;
  late String _metode;
  String? _kategoriId;
  bool _sedangMenyimpan = false;

  bool get _modeUbah => widget.transaksiAwal != null;

  static const List<String> _daftarMetode = ['Tunai', 'Transfer', 'E-Wallet'];

  @override
  void initState() {
    super.initState();
    final awal = widget.transaksiAwal;
    _tipe = awal?.tipe ?? TipeTransaksi.masuk;
    _tanggal = awal?.tanggal ?? DateTime.now();
    _metode = awal?.metode ?? _daftarMetode.first;
    if (awal != null) {
      _judul.text = awal.judul;
      _nominal.text = awal.nominalRupiah.toString();
      _dicatatOleh.text = awal.dicatatOleh;
      _catatan.text = awal.catatan ?? '';
      _kategoriId = awal.kategoriId;
    } else {
      _dicatatOleh.text = 'Bendahara';
    }
    // context.read aman di initState (bukan watch/listen).
    final kas = context.read<KasProvider>();
    final daftar = kas.kategoriUntuk(_tipe);
    if (daftar.isEmpty) {
      _kategoriId = null;
    } else if (_kategoriId == null || !daftar.any((k) => k.id == _kategoriId)) {
      _kategoriId = daftar.first.id;
    }
  }

  @override
  void dispose() {
    _judul.dispose();
    _nominal.dispose();
    _dicatatOleh.dispose();
    _catatan.dispose();
    super.dispose();
  }

  void _gantiTipe(TipeTransaksi tipeBaru) {
    final kas = context.read<KasProvider>();
    final daftar = kas.kategoriUntuk(tipeBaru);
    setState(() {
      _tipe = tipeBaru;
      _kategoriId = daftar.isNotEmpty ? daftar.first.id : null;
    });
  }

  Future<void> _pilihTanggal() async {
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (dipilih != null && mounted) {
      setState(() => _tanggal = dipilih);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_kategoriId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kategori wajib dipilih.')));
      return;
    }

    final catatanTeks = _catatan.text.trim();
    final transaksi = TransaksiKas(
      id: widget.transaksiAwal?.id ?? KasProvider.buatIdBaru(),
      judul: _judul.text.trim(),
      nominalRupiah: int.parse(_nominal.text.trim()),
      tipe: _tipe,
      kategoriId: _kategoriId!,
      tanggal: _tanggal,
      metode: _metode,
      dicatatOleh: _dicatatOleh.text.trim(),
      catatan: catatanTeks.isEmpty ? null : catatanTeks,
    );

    setState(() => _sedangMenyimpan = true);
    final kas = context.read<KasProvider>();
    final sukses = _modeUbah
        ? await kas.perbaruiTransaksi(transaksi)
        : await kas.tambahTransaksi(transaksi);
    if (!mounted) return;
    setState(() => _sedangMenyimpan = false);
    if (sukses) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(kas.errorMessage ?? 'Gagal menyimpan transaksi.'),
        ),
      );
    }
  }

  /// Label field yang TERPISAH di atas kolomnya (bukan labelText di dalam
  /// kolom), supaya judul field tidak terlihat menempel pada kolom isian.
  Widget _labelForm(String teks) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      teks,
      style: const TextStyle(
        color: AppColors.teks,
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final kas = context.watch<KasProvider>();
    final daftarKategori = kas.kategoriUntuk(_tipe);

    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Transaksi' : 'Tambah Transaksi'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _labelForm('Judul*'),
            TextFormField(
              controller: _judul,
              decoration: const InputDecoration(
                hintText: 'Contoh: Iuran anggota Desember',
              ),
              textInputAction: TextInputAction.next,
              validator: (nilai) => (nilai == null || nilai.trim().isEmpty)
                  ? 'Judul wajib diisi'
                  : null,
            ),
            const SizedBox(height: 20),
            _labelForm('Nominal (Rp)*'),
            TextFormField(
              controller: _nominal,
              decoration: const InputDecoration(hintText: '50000'),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              validator: (nilai) {
                if (nilai == null || nilai.trim().isEmpty) {
                  return 'Nominal wajib diisi';
                }
                final angka = int.tryParse(nilai.trim());
                if (angka == null || angka <= 0) {
                  return 'Nominal harus angka lebih dari 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _labelForm('Tipe*'),
            SegmentedButton<TipeTransaksi>(
              segments: const [
                ButtonSegment(
                  value: TipeTransaksi.masuk,
                  icon: Icon(Icons.arrow_downward),
                  label: Text('Masuk'),
                ),
                ButtonSegment(
                  value: TipeTransaksi.keluar,
                  icon: Icon(Icons.arrow_upward),
                  label: Text('Keluar'),
                ),
              ],
              selected: {_tipe},
              onSelectionChanged: (pilihan) => _gantiTipe(pilihan.first),
            ),
            const SizedBox(height: 20),
            _labelForm('Kategori*'),
            DropdownButtonFormField<String>(
              // Key berubah saat tipe/kategori berubah agar initialValue
              // yang baru benar-benar dipakai widget.
              key: ValueKey('kategori-${_tipe.name}-$_kategoriId'),
              initialValue: _kategoriId,
              decoration: const InputDecoration(),
              items: daftarKategori
                  .map(
                    (k) => DropdownMenuItem(value: k.id, child: Text(k.nama)),
                  )
                  .toList(),
              onChanged: (nilai) => setState(() => _kategoriId = nilai),
              validator: (nilai) =>
                  nilai == null ? 'Kategori wajib dipilih' : null,
            ),
            const SizedBox(height: 20),
            _labelForm('Tanggal*'),
            InkWell(
              onTap: _pilihTanggal,
              child: InputDecorator(
                decoration: const InputDecoration(),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      formatTanggal(_tanggal),
                      style: const TextStyle(color: AppColors.teks),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _labelForm('Metode Pembayaran*'),
            DropdownButtonFormField<String>(
              key: ValueKey('metode-$_metode'),
              initialValue: _metode,
              decoration: const InputDecoration(),
              items: _daftarMetode
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (nilai) {
                if (nilai != null) setState(() => _metode = nilai);
              },
            ),
            const SizedBox(height: 20),
            _labelForm('Dicatat Oleh*'),
            TextFormField(
              controller: _dicatatOleh,
              decoration: const InputDecoration(hintText: 'Nama pencatat'),
              textInputAction: TextInputAction.next,
              validator: (nilai) => (nilai == null || nilai.trim().isEmpty)
                  ? 'Nama pencatat wajib diisi'
                  : null,
            ),
            const SizedBox(height: 20),
            _labelForm('Catatan (opsional)'),
            TextFormField(
              controller: _catatan,
              decoration: const InputDecoration(
                hintText: 'Keterangan tambahan',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _sedangMenyimpan ? null : _simpan,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                child: _sedangMenyimpan
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_modeUbah ? 'Simpan Perubahan' : 'Simpan Transaksi'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
