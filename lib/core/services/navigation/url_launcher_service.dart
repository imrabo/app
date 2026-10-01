import 'package:url_launcher/url_launcher.dart';

abstract interface class UrlLauncherService {
  Future<bool> canLaunch(Uri uri);

  Future<bool> launch(Uri uri, {bool external = true});
}

class AppUrlLauncherService implements UrlLauncherService {
  @override
  Future<bool> canLaunch(Uri uri) {
    return canLaunchUrl(uri);
  }

  @override
  Future<bool> launch(Uri uri, {bool external = true}) {
    return launchUrl(
      uri,
      mode: external
          ? LaunchMode.externalApplication
          : LaunchMode.inAppBrowserView,
    );
  }
}
