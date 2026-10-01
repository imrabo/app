import 'package:flutter/material.dart';
import 'package:imrabo/core/di/locator.dart';

import 'routes.dart';

class ImraboApp extends StatelessWidget {
  const ImraboApp({super.key});

  @override
  Widget build(BuildContext context) {
    
    return MaterialApp(
      title: 'ImRabo',
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
