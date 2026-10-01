import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:imrabo/core/constants/route_names.dart';
import 'package:imrabo/core/theme/app_theme.dart';
import 'package:imrabo/core/ui/banners/connectivity_banner.dart';
import 'package:imrabo/core/ui/wrappers/local_auth_wrapper.dart';
import 'package:imrabo/core/utils/app_localizations_service.dart';
import 'package:imrabo/core/utils/app_navigation.dart';
import 'package:imrabo/features/theme/theme_bloc.dart';
import 'package:imrabo/features/theme/theme_state.dart';
import 'package:imrabo/l10n/app_localizations.dart';
// import 'package:imrabo/l10n/app_localizations.dart';
import 'package:imrabo/routes.dart'; // This is the file containing AppRoutes

class ImraboApp extends StatelessWidget {
  const ImraboApp({super.key});

  @override
  Widget build(BuildContext context) => ScreenUtilInit(
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (context, child) {
      return BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return MaterialApp(
            title: AppLocalizationsService.appName,
            debugShowCheckedModeBanner: false,
            navigatorKey: NavigationService.navigatorKey,
            builder: (context, child) {
              AppLocalizationsService.update(AppLocalizations.of(context));
              return ConnectivityBanner(
                child: LocalAuthenticationWrapper(
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: state.themeMode,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
            ],

            supportedLocales: AppLocalizations.supportedLocales,
            // Use a builder to handle navigation for initial routing
            initialRoute: AppRouteNames.splash,
            onGenerateRoute: AppRoutes
                .generateRoute, // Still use this for named routes navigation
          );
        },
      );
    },
  );
}
