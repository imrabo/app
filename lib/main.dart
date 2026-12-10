import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
// import 'package:imrabo/core/storage/database.dart';
import 'app.dart';
import 'core/di/locator.dart';
import 'features/connectors/runtime/connector_install_service.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/settings/presentation/bloc/settings_event.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LucideIcons.forceCompileTimeTreeShaking();

  await setupLocator();
  await locator<ConnectorInstallService>().restoreInstalled();
  // locator<AppDatabase>().deleteDatabase();
  locator<SettingsBloc>().add(const LoadSettings());

  runApp(const ImraboApp());
}
