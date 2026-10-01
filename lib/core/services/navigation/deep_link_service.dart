import 'dart:async';

import 'package:app_links/app_links.dart';

abstract interface class DeepLinkService {
  Future<void> initialize();

  Stream<Uri> get links;

  Future<Uri?> getInitialLink();

  Future<void> dispose();
}

class AppDeepLinkService implements DeepLinkService {
  final AppLinks _appLinks = AppLinks();

  final StreamController<Uri> _controller = StreamController<Uri>.broadcast();

  StreamSubscription<Uri>? _subscription;

  Uri? _initialLink;

  @override
  Future<void> initialize() async {
    _initialLink = await _appLinks.getInitialLink();

    _subscription = _appLinks.uriLinkStream.listen((uri) {
      _controller.add(uri);
    });
  }

  @override
  Stream<Uri> get links => _controller.stream;

  @override
  Future<Uri?> getInitialLink() async {
    return _initialLink;
  }

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    await _controller.close();
  }
}
