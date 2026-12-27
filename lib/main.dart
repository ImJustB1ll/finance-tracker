import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/providers/finance_provider.dart';
import 'core/services/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);
  await initializeDateFormatting('en_US', null);

  await Hive.initFlutter();
  await LocalStorageService.instance.init();

  final financeProvider = FinanceProvider();
  await financeProvider.bootstrap();

  runApp(FinanceTrackerApp(financeProvider: financeProvider));
}