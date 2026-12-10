import 'package:flutter/material.dart';

/// Shared typography styles for the ImRabo design system.
class AppTypography {
  AppTypography._();

  static const TextStyle display = TextStyle(fontSize: 28, height: 1.15, fontWeight: FontWeight.w600);
  static const TextStyle heading = TextStyle(fontSize: 24, height: 1.2, fontWeight: FontWeight.w600);
  static const TextStyle sectionHeading = TextStyle(fontSize: 18, height: 1.3, fontWeight: FontWeight.w600);
  static const TextStyle body = TextStyle(fontSize: 16, height: 1.5, fontWeight: FontWeight.w400);
  static const TextStyle secondaryBody = TextStyle(fontSize: 14, height: 1.45, fontWeight: FontWeight.w400);
  static const TextStyle metadata = TextStyle(fontSize: 12, height: 1.4, fontWeight: FontWeight.w400);
  static const TextStyle smallLabel = TextStyle(fontSize: 11, height: 1.2, fontWeight: FontWeight.w500);
  static const TextStyle code = TextStyle(fontSize: 13, height: 1.5, fontFamily: 'monospace');
}
