import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imrabo/core/theme/app_theme.dart';

double _contrastRatio(Color foreground, Color background) {
  final foregroundLuminance = foreground.computeLuminance();
  final backgroundLuminance = background.computeLuminance();
  final lighter = foregroundLuminance > backgroundLuminance
      ? foregroundLuminance
      : backgroundLuminance;
  final darker = foregroundLuminance > backgroundLuminance
      ? backgroundLuminance
      : foregroundLuminance;
  return (lighter + 0.05) / (darker + 0.05);
}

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

    test('keeps primary text contrast above WCAG AA for normal text', () {
      expect(
        _contrastRatio(
          AppTheme.light.colorScheme.onSurface,
          AppTheme.light.colorScheme.surface,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          AppTheme.dark.colorScheme.onSurface,
          AppTheme.dark.colorScheme.surface,
        ),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('keeps secondary text contrast above WCAG AA for normal text', () {
      expect(
        _contrastRatio(
          AppTheme.light.colorScheme.onSurfaceVariant,
          AppTheme.light.colorScheme.surface,
        ),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(
          AppTheme.dark.colorScheme.onSurfaceVariant,
          AppTheme.dark.colorScheme.surface,
        ),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('uses padded touch targets for interactive controls', () {
      expect(
        AppTheme.light.materialTapTargetSize,
        MaterialTapTargetSize.padded,
      );
      expect(
        AppTheme.dark.materialTapTargetSize,
        MaterialTapTargetSize.padded,
      );
      expect(
        AppTheme.light.filledButtonTheme.style?.minimumSize?.resolve({})?.height,
        greaterThanOrEqualTo(44),
      );
      expect(
        AppTheme.dark.filledButtonTheme.style?.minimumSize?.resolve({})?.height,
        greaterThanOrEqualTo(44),
      );
    });

    test('uses shared rounded fields and restrained card elevation', () {
      final lightBorder = AppTheme.light.inputDecorationTheme.enabledBorder
          as OutlineInputBorder;
      final darkBorder = AppTheme.dark.inputDecorationTheme.enabledBorder
          as OutlineInputBorder;

      expect(lightBorder.borderRadius, BorderRadius.circular(AppTheme.radiusMd));
      expect(darkBorder.borderRadius, BorderRadius.circular(AppTheme.radiusMd));
      expect(AppTheme.light.cardTheme.elevation, 0);
      expect(AppTheme.dark.cardTheme.elevation, 0);
    });
  });
}
