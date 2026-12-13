import 'package:material_ui/material_ui.dart';

import '../screens/home_shell.dart';
import 'theme.dart';

/// Widget akar aplikasi CineKas.
///
/// Provider state (`KasProvider`) dipasang di `main.dart` di atas widget
/// ini, supaya widget ini mudah diuji (test memasang provider yang sama).
class CineKasApp extends StatelessWidget {
  const CineKasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineKas',
      debugShowCheckedModeBanner: false,
      theme: temaCineKas(),
      home: const HomeShell(),
    );
  }
}
