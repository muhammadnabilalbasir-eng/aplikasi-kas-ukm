import 'package:material_ui/material_ui.dart';

import '../screens/home_shell.dart';
import 'theme.dart';

/// Widget akar aplikasi KasCinema Sutha.
///
/// Provider state (`KasProvider`) dipasang di `main.dart` di atas widget
/// ini, supaya widget ini mudah diuji (test memasang provider yang sama).
class KasCinemaApp extends StatelessWidget {
  const KasCinemaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KasCinema Sutha',
      debugShowCheckedModeBanner: false,
      theme: temaKasCinema(),
      home: const HomeShell(),
    );
  }
}
