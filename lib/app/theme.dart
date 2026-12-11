import 'package:material_ui/material_ui.dart';

/// Palet warna mengikuti logo Cinema UINSutha (teal → cyan):
/// `#0499AD` (teal logo), `#07AFC9`, dan `#20C7D7` (cyan terang).
/// Latar memakai turunan gelap dari teal yang sama agar teks tetap terbaca.
/// Pemasukan hijau, pengeluaran merah (konsisten di seluruh layar).
abstract final class AppColors {
  /// Latar layar: teal sangat gelap (turunan `#0499AD`).
  static const latar = Color(0xFF062E37);

  /// Latar kartu di atas [latar].
  static const kartu = Color(0xFF0A4250);

  /// Teal utama logo Cinema UINSutha.
  static const utama = Color(0xFF0499AD);

  /// Cyan terang logo Cinema UINSutha (aksi utama: tombol, FAB, gradasi).
  static const aksen = Color(0xFF20C7D7);

  static const masuk = Color(0xFF2FBF71);
  static const keluar = Color(0xFFE5534B);
  static const textSecondary = Color(0xFFA9D6DE);
}

ThemeData temaKasCinema() {
  final skema = ColorScheme.dark(
    primary: AppColors.aksen,
    onPrimary: AppColors.latar,
    secondary: AppColors.utama,
    surface: AppColors.kartu,
    onSurface: Colors.white,
    error: AppColors.keluar,
  );

  return ThemeData(
    colorScheme: skema,
    scaffoldBackgroundColor: AppColors.latar,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.latar,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardTheme: const CardThemeData(
      color: AppColors.kartu,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.kartu,
      indicatorColor: AppColors.aksen.withValues(alpha: 0.25),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(color: Colors.white, fontSize: 12),
      ),
      iconTheme: WidgetStateProperty.all(
        const IconThemeData(color: Colors.white),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.aksen,
      foregroundColor: AppColors.latar,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.aksen,
        foregroundColor: AppColors.latar,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.kartu,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
