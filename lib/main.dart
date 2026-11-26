import 'package:flutter/material.dart';
// import 'package:imrabo/core/storage/database.dart';
import 'app.dart';
import 'core/di/locator.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/settings/presentation/bloc/settings_event.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await setupLocator();
  // locator<AppDatabase>().deleteDatabase();
  locator<SettingsBloc>().add(const LoadSettings());

  runApp(const ImraboApp());
}
