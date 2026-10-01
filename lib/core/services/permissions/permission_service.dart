import 'package:permission_handler/permission_handler.dart';

enum AppPermission { notifications, microphone, camera, photos, storage }

enum AppPermissionStatus {
  granted,
  denied,
  restricted,
  permanentlyDenied,
  limited,
  unavailable,
}

abstract interface class PermissionService {
  Future<AppPermissionStatus> check(AppPermission permission);

  Future<AppPermissionStatus> request(AppPermission permission);

  Future<bool> isGranted(AppPermission permission);

  Future<void> openSettings();
}

class AppPermissionService implements PermissionService {
  Permission _map(AppPermission permission) {
    switch (permission) {
      case AppPermission.notifications:
        return Permission.notification;

      case AppPermission.microphone:
        return Permission.microphone;

      case AppPermission.camera:
        return Permission.camera;

      case AppPermission.photos:
        return Permission.photos;

      case AppPermission.storage:
        return Permission.storage;
    }
  }

  AppPermissionStatus _mapStatus(PermissionStatus status) {
    switch (status) {
      case PermissionStatus.granted:
        return AppPermissionStatus.granted;

      case PermissionStatus.denied:
        return AppPermissionStatus.denied;

      case PermissionStatus.restricted:
        return AppPermissionStatus.restricted;

      case PermissionStatus.permanentlyDenied:
        return AppPermissionStatus.permanentlyDenied;

      case PermissionStatus.limited:
        return AppPermissionStatus.limited;

      case PermissionStatus.provisional:
        return AppPermissionStatus.granted;
    }
  }

  @override
  Future<AppPermissionStatus> check(AppPermission permission) async {
    final status = await _map(permission).status;
    return _mapStatus(status);
  }

  @override
  Future<AppPermissionStatus> request(AppPermission permission) async {
    final status = await _map(permission).request();
    return _mapStatus(status);
  }

  @override
  Future<bool> isGranted(AppPermission permission) async {
    return _map(permission).isGranted;
  }

  @override
  Future<void> openSettings() async {
    await openAppSettings();
  }
}
