import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/settings/data/enums/theme_mode_enum.dart';
import 'package:imrabo/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:imrabo/features/settings/presentation/bloc/settings_state.dart';

import 'routes.dart';

class ImraboApp extends StatelessWidget {
  const ImraboApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: locator<SettingsBloc>(),
      child: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          final themeMode = switch (state.settings?.themeMode) {
            ThemeModeType.light => ThemeMode.light,
            ThemeModeType.dark => ThemeMode.dark,
            ThemeModeType.system || null => ThemeMode.system,
          };
          return MaterialApp(
            title: 'ImRabo',
            debugShowCheckedModeBanner: false,
            themeMode: themeMode,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF5167D8),
                brightness: Brightness.light,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF9AA8FF),
                brightness: Brightness.dark,
              ),
            ),
            initialRoute: AppRoutes.home,
            onGenerateRoute: AppRoutes.generateRoute,
          );
        },
      ),
    );
  }
}
