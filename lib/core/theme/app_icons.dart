import 'package:flutter/material.dart';

/// Central icon sizing and standard Flutter icon mappings.
///
/// This keeps dimensions consistent while the application migrates icon
/// widgets by feature. Custom brand artwork remains an asset.
class AppIcons {
  AppIcons._();

  static const double xs = 14;
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 22;
  static const double xl = 24;

  static const IconData menu = Icons.menu_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData add = Icons.add_rounded;
  static const IconData send = Icons.arrow_upward_rounded;
  static const IconData attach = Icons.attach_file_rounded;
  static const IconData microphone = Icons.mic_none_rounded;
  static const IconData refresh = Icons.refresh_rounded;
  static const IconData more = Icons.more_horiz_rounded;
}
