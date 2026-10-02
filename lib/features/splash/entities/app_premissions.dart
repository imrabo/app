import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

enum AppPermissionType {
  microphone,
  speech,
  notifications,
  camera,
  photos,
  location,
  contacts,
  calendar,
  reminders,
  bluetooth,
  nearbyDevices,
  storage,
  localNetwork,
  biometric,
}

class AppPermission {
  final AppPermissionType type;
  final String title;
  final String description;
  final IconData icon;
  final Permission permission;
  final bool required;

  const AppPermission({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.permission,
    this.required = false,
  });
}
