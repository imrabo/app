import 'dart:async';

import 'package:flutter/widgets.dart';

enum AppLifecycleState { resumed, inactive, paused, detached, hidden }

abstract interface class AppLifecycleService {
  AppLifecycleState get currentState;

  Stream<AppLifecycleState> get stateStream;

  Future<void> initialize();

  Future<void> dispose();
}

class FlutterAppLifecycleService
    with WidgetsBindingObserver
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
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _state = state;
    _controller.add(state);
  }

  @override
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _controller.close();
  }
}
