import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/database/database_init.dart';
import 'core/demo/demo_seed_service.dart';
import 'database/database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDatabaseFactory();
  await DemoSeedService(DatabaseHelper.instance).seedIfEmpty();
  runApp(const ProviderScope(child: KingdomQuestApp()));
}
