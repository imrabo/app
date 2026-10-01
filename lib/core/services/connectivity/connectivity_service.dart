import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

enum NetworkType { none, wifi, mobile, ethernet, unknown }

abstract interface class ConnectivityService {
  Future<void> initialize();

  Future<bool> get isOnline;

  Future<NetworkType> get networkType;

  Stream<bool> get onlineStream;

  Stream<NetworkType> get networkTypeStream;

  Future<void> dispose();
}

class AppConnectivityService implements ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  final StreamController<bool> _onlineController =
      StreamController<bool>.broadcast();

  final StreamController<NetworkType> _typeController =
      StreamController<NetworkType>.broadcast();

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  bool _isOnline = false;
  NetworkType _networkType = NetworkType.unknown;

  @override
  Future<void> initialize() async {
    final result = await _connectivity.checkConnectivity();

    _update(result);

    _subscription = _connectivity.onConnectivityChanged.listen(_update);
  }

  void _update(List<ConnectivityResult> results) {
    final type = _mapType(results);

    final online =
        !results.contains(ConnectivityResult.none) && results.isNotEmpty;

    _isOnline = online;
    _networkType = type;

    _onlineController.add(online);
    _typeController.add(type);
  }

  NetworkType _mapType(List<ConnectivityResult> results) {
    if (results.contains(ConnectivityResult.wifi)) {
      return NetworkType.wifi;
    }

    if (results.contains(ConnectivityResult.mobile)) {
      return NetworkType.mobile;
    }

    if (results.contains(ConnectivityResult.ethernet)) {
      return NetworkType.ethernet;
    }

    if (results.contains(ConnectivityResult.none)) {
      return NetworkType.none;
    }

    return NetworkType.unknown;
  }

  @override
  Future<bool> get isOnline async => _isOnline;

  @override
  Future<NetworkType> get networkType async => _networkType;

  @override
  Stream<bool> get onlineStream => _onlineController.stream;

  @override
  Stream<NetworkType> get networkTypeStream => _typeController.stream;

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    await _onlineController.close();
    await _typeController.close();
  }
}
