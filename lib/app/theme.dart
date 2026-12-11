import 'package:material_ui/material_ui.dart';

/// Tema "cinema": navy gelap + aksen emas marquee.
/// Pemasukan hijau, pengeluaran merah (konsisten di seluruh layar).
abstract final class AppColors {
  static const navy = Color(0xFF0F1B2D);
  static const navyCard = Color(0xFF1A2A42);
  static const gold = Color(0xFFE8B33D);
  static const masuk = Color(0xFF2FBF71);
  static const keluar = Color(0xFFE5534B);
  static const textSecondary = Color(0xFFB8C4D6);
}

ThemeData temaKasCinema() {
  final skema = ColorScheme.dark(
    primary: AppColors.gold,
    onPrimary: AppColors.navy,
    secondary: AppColors.gold,
    surface: AppColors.navyCard,
    onSurface: Colors.white,
    error: AppColors.keluar,
  );

  return ThemeData(
    colorScheme: skema,
    scaffoldBackgroundColor: AppColors.navy,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    cardTheme: const CardThemeData(
      color: AppColors.navyCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.navyCard,
      indicatorColor: AppColors.gold.withValues(alpha: 0.25),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(color: Colors.white, fontSize: 12),
      ),
      iconTheme: WidgetStateProperty.all(
        const IconThemeData(color: Colors.white),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.gold,
      foregroundColor: AppColors.navy,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.navy,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.navyCard,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    ),
  );
}
