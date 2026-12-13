import 'package:material_ui/material_ui.dart';

import 'beranda_screen.dart';
import 'form_transaksi_screen.dart';
import 'kategori_screen.dart';
import 'laporan_screen.dart';
import 'transaksi_screen.dart';

/// Kerangka utama: AppBar + NavigationBar 4 tab + tombol tambah.
///
/// Tab: Beranda, Transaksi, Laporan, Kategori.
/// Form transaksi dibuka lewat push (FAB) dan kembali dengan pop.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tabAktif = 0;

  static const List<String> _judulTab = [
    'KasCinema Sutha',
    'Transaksi',
    'Laporan',
    'Kategori',
  ];

  static const List<Widget> _halaman = [
    BerandaScreen(),
    TransaksiScreen(),
    LaporanScreen(),
    KategoriScreen(),
  ];

  void _bukaForm() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const FormTransaksiScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_judulTab[_tabAktif]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Image.asset(
                  'assets/logo.png',
                  height: 28,
                  fit: BoxFit.contain,
                  semanticLabel: 'Logo Cinema UINSutha',
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _tabAktif, children: _halaman),
      floatingActionButton: _tabAktif < 2
          ? FloatingActionButton.extended(
              onPressed: _bukaForm,
              icon: const Icon(Icons.add),
              label: const Text('Transaksi'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabAktif,
        onDestinationSelected: (indeks) => setState(() => _tabAktif = indeks),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transaksi',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
          NavigationDestination(
            icon: Icon(Icons.category_outlined),
            selectedIcon: Icon(Icons.category),
            label: 'Kategori',
          ),
        ],
      ),
    );
  }
}
