import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/services/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);
  await initializeDateFormatting('en_US', null);

  // Platform init first — sets the Hive storage directory.
  await Hive.initFlutter();

  // Register adapters + open boxes. Safe to call before any UI runs.
  await LocalStorageService.instance.init();

  runApp(const FinanceTrackerApp());
}
