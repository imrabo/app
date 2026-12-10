import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Central Lucide icon sizing and semantic mappings.
///
/// Use these mappings for common interface controls. Custom brand artwork
/// remains an image asset and must not be replaced with generic icons.
class AppIcons {
  AppIcons._();

  static const double xs = 14;
  static const double sm = 16;
  static const double md = 20;
  static const double lg = 22;
  static const double xl = 24;

  static const IconData menu = LucideIcons.menu;
  static const IconData close = LucideIcons.x;
  static const IconData search = LucideIcons.search;
  static const IconData add = LucideIcons.plus;
  static const IconData send = LucideIcons.arrowUp;
  static const IconData attach = LucideIcons.paperclip;
  static const IconData microphone = LucideIcons.mic;
  static const IconData refresh = LucideIcons.refreshCw;
  static const IconData more = LucideIcons.ellipsis;
}
