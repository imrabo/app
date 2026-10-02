import 'package:imrabo/core/services/navigation/url_launcher_service.dart';

class NavigationCapability {
  final UrlLauncherService urlLauncher;
  const NavigationCapability({required this.urlLauncher});
  Future<bool> openUrl(Uri uri, {bool external = true}) =>
      urlLauncher.launch(uri, external: external);
  Future<bool> canOpen(Uri uri) => urlLauncher.canLaunch(uri);
}
