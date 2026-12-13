import 'package:material_ui/material_ui.dart';

/// Palet warna mengikuti logo Cinema UINSutha (teal → cyan):
/// `#0499AD` (teal logo) dan `#20C7D7` (cyan terang), di atas latar
/// **putih** dengan teks teal gelap agar terbaca jelas. Logo asli
/// berlatar putih sehingga menyatu langsung dengan AppBar putih
/// tanpa kotak latar yang terlihat.
/// Pemasukan hijau gelap, pengeluaran merah (keduanya terbaca di putih).
abstract final class AppColors {
  /// Latar layar: putih.
  static const latar = Color(0xFFFFFFFF);

  /// Latar kartu/isian: tint teal sangat terang di atas putih.
  static const kartu = Color(0xFFF2F8F9);

  /// Garis tepi kartu agar tetap terpisah dari latar putih.
  static const kartuBatas = Color(0xFFD7E7EC);

  /// Teal utama logo Cinema UINSutha.
  static const utama = Color(0xFF0499AD);

  /// Cyan terang logo Cinema UINSutha (indikator & grafik).
  static const aksen = Color(0xFF20C7D7);

  /// Teks utama: teal sangat gelap (turunan `#0499AD`).
  static const teks = Color(0xFF062E37);

  /// Teks sekunder: abu teal yang tetap terbaca di putih.
  static const textSecondary = Color(0xFF5F7D86);

  static const masuk = Color(0xFF178A50);
  static const keluar = Color(0xFFD64541);
}

ThemeData temaCineKas() {
  final skema = ColorScheme.light(
    primary: AppColors.utama,
    onPrimary: Colors.white,
    secondary: AppColors.aksen,
    surface: AppColors.kartu,
    onSurface: AppColors.teks,
    error: AppColors.keluar,
  );

  return ThemeData(
    colorScheme: skema,
    scaffoldBackgroundColor: AppColors.latar,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.latar,
      foregroundColor: AppColors.teks,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: AppColors.teks,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
        side: BorderSide(color: AppColors.kartuBatas),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.aksen.withValues(alpha: 0.3),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(color: AppColors.teks, fontSize: 12),
      ),
      iconTheme: WidgetStateProperty.all(
        const IconThemeData(color: AppColors.teks),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.utama,
      foregroundColor: Colors.white,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.utama,
        foregroundColor: Colors.white,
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
