import 'package:imrabo/core/services/permissions/permission_service.dart';

class PermissionCapability {
  final PermissionService service;
  const PermissionCapability({required this.service});

  AppPermission _parse(String value) => AppPermission.values.byName(value);
  Future<AppPermissionStatus> check(String permission) =>
      service.check(_parse(permission));
  Future<AppPermissionStatus> request(String permission) =>
      service.request(_parse(permission));
  Future<bool> isGranted(String permission) =>
      service.isGranted(_parse(permission));
  Future<void> openSettings() => service.openSettings();
}
