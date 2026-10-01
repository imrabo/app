import 'dart:async';

import 'package:flutter/widgets.dart' as flutter;

enum AppLifecycleState { resumed, inactive, paused, detached, hidden }

abstract interface class AppLifecycleService {
  AppLifecycleState get currentState;

  Stream<AppLifecycleState> get stateStream;

  Future<void> initialize();

  Future<void> dispose();
}

class FlutterAppLifecycleService
    with flutter.WidgetsBindingObserver
    implements AppLifecycleService {
  final StreamController<AppLifecycleState> _controller =
      StreamController<AppLifecycleState>.broadcast();

  AppLifecycleState _state = AppLifecycleState.resumed;

  @override
  AppLifecycleState get currentState => _state;

  @override
  Stream<AppLifecycleState> get stateStream => _controller.stream;

  @override
  Future<void> initialize() async {
    flutter.WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(flutter.AppLifecycleState state) {
    final lifecycleState = switch (state) {
      flutter.AppLifecycleState.resumed => AppLifecycleState.resumed,
      flutter.AppLifecycleState.inactive => AppLifecycleState.inactive,
      flutter.AppLifecycleState.paused => AppLifecycleState.paused,
      flutter.AppLifecycleState.detached => AppLifecycleState.detached,
      flutter.AppLifecycleState.hidden => AppLifecycleState.hidden,
    };
    _state = lifecycleState;
    _controller.add(lifecycleState);
  }

  @override
  Future<void> dispose() async {
    flutter.WidgetsBinding.instance.removeObserver(this);
    await _controller.close();
  }
}
