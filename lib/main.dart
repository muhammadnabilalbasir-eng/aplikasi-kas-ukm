import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app/app.dart';
import 'providers/kas_provider.dart';
import 'services/database_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  DatabaseService.siapkanFactoryDesktop();
  runApp(
    ChangeNotifierProvider(
      create: (_) => KasProvider()..muatData(),
      child: const KasCinemaApp(),
    ),
  );
}
