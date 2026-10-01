import 'package:flutter/material.dart';
import 'package:imrabo/core/storage/database.dart';

import 'app.dart';
import 'core/di/locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupLocator();

  locator<AppDatabase>().deleteDatabase();

  runApp(const ImraboApp());
}
