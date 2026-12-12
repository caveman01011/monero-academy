import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'controllers/mining_controller.dart';
import 'controllers/progress_controller.dart';
import 'data/app_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');

  final db = AppDatabase();
  await db.open();
  await db.seedIfEmpty();

  final progress = ProgressController(db);
  final mining = MiningController(db);
  await Future.wait([progress.load(), mining.load()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: progress),
        ChangeNotifierProvider.value(value: mining),
      ],
      child: const MoneroAcademyApp(),
    ),
  );
}
