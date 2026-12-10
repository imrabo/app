import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imrabo/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('provides Material 3 light and dark themes', () {
      expect(AppTheme.light.useMaterial3, isTrue);
      expect(AppTheme.dark.useMaterial3, isTrue);
      expect(AppTheme.light.brightness, Brightness.light);
      expect(AppTheme.dark.brightness, Brightness.dark);
    });

    test('uses the shared rounded radius scale', () {
      expect(AppTheme.radiusXs, 4);
      expect(AppTheme.radiusSm, 8);
      expect(AppTheme.radiusMd, 12);
      expect(AppTheme.radiusLg, 16);
      expect(AppTheme.radiusXl, 20);
      expect(AppTheme.radius2xl, 24);
    });

    test('preserves Inter typography in both themes', () {
      expect(AppTheme.light.fontFamily, 'Inter');
      expect(AppTheme.dark.fontFamily, 'Inter');
    });
  });
}
