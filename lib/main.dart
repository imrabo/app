import 'dart:async';
import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/app.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/services/firebase_msg_services.dart';
import 'package:imrabo/core/services/index.dart';
import 'package:imrabo/features/theme/theme_bloc.dart';
import 'package:imrabo/features/theme/theme_event.dart';
import 'package:imrabo/firebase/firebase_options_prod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

Future<void> main() async {
  try {
    log('MAIN: Initializing Flutter binding');
    SentryWidgetsFlutterBinding.ensureInitialized();

    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

    log('MAIN: Flutter binding initialized');
  } catch (e, st) {
    log('MAIN: Error initializing Flutter binding\n$e\n$st');
  }

  try {
    log('MAIN: Initializing Firebase');
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Firestore offline persistence
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );

    log('MAIN: Firebase initialized');
    log('MAIN: Firestore persistence enabled');
    log('MAIN: Firebase initialized');
  } catch (e, st) {
    log('MAIN: Error initializing Firebase\n$e\n$st');
  }

  try {
    log('MAIN: Setting up dependency injection');
    await setupDependencies();
    log('MAIN: Dependency injection initialized');
  } catch (e, st) {
    log('MAIN: Error setting up dependency injection\n$e\n$st');
  }

  try {
    await locator<NotificationService>().initialize();
    final FCMService fcmService = locator<FCMService>();
    // initialize firebase messaging service
    log('MAIN: initializing Firebase Messaging Service');
    await fcmService.initFCM();
    log('MAIN: Firebase Messaging Service initialized');
  } catch (ex, st) {
    log('ERROR IN MAIN(FCMService().initFCM). $ex $st');
  }

  try {
    log('MAIN: Activating Firebase App Check');
    await FirebaseAppCheck.instance.activate();

    if (kDebugMode) {
      final token = await FirebaseAppCheck.instance.getToken();
      debugPrint('App Check Token: $token');
    }

    log('MAIN: Firebase App Check activated');
    Sentry.logger.fmt.info("Test log from %s", ["Sentry"]);
  } catch (e, st) {
    log('MAIN: Error activating Firebase App Check\n$e\n$st');
  }

  try {
    if (kDebugMode) {
      log('MAIN: Running Imrabo in debug mode');
      runApp(
        BlocProvider.value(
          value: locator<ThemeBloc>()..add(const LoadTheme()),
          child: const ImraboApp(),
        ),
      );
    } else {
      log('MAIN: Initializing Sentry');

      await SentryFlutter.init(
        (options) {
          options.dsn =
              'https://f45960b2b416ae4242d4684f53a99a73@o4511457755660288.ingest.us.sentry.io/4511457759264768';

          options.sendDefaultPii = true;
          options.tracesSampleRate = 0.0;
          options.enableAutoSessionTracking = true;
          options.enableAppHangTracking = true;
          options.enableLogs = true;
          options.debug = false;
          options.environment = 'development';
        },
        appRunner: () => runApp(
          SentryWidget(
            child: BlocProvider.value(
              value: locator<ThemeBloc>()..add(const LoadTheme()),
              child: const ImraboApp(),
            ),
          ),
        ),
      );
    }
  } catch (e, st) {
    log('MAIN: Error starting application\n$e\n$st');
  }
}
