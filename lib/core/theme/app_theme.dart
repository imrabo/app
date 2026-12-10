import 'package:flutter/material.dart';

/// ============================================================================
/// IMRABO APPLICATION THEME
/// ============================================================================
///
/// Design language:
///
/// - Vector-oriented
/// - Squared / geometric surfaces
/// - Strong borders
/// - Minimal elevation
/// - Dense information layouts
/// - Consistent 4px spacing system
/// - Material 3
///
/// The theme intentionally avoids excessive rounded corners and floating
/// surfaces.
///
/// ============================================================================

class AppTheme {
  AppTheme._();

  // ==========================================================================
  // DESIGN TOKENS
  // ==========================================================================

  static const double radiusNone = 0;
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radius2xl = 24;

  static const double borderWidth = 1;
  static const double borderWidthStrong = 1.5;

  static const double elevationNone = 0;
  static const double elevationLow = 1;
  static const double elevationMedium = 2;

  // ==========================================================================
  // SPACING
  // ==========================================================================

  static const double space1 = 4;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 20;
  static const double space6 = 24;
  static const double space8 = 32;
  static const double space10 = 40;
  static const double space12 = 48;

  // ==========================================================================
  // LIGHT COLORS
  // ==========================================================================

  static const Color lightPrimary = Color(0xFF171717);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);

  static const Color lightSecondary = Color(0xFF525252);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);

  static const Color lightTertiary = Color(0xFF737373);
  static const Color lightOnTertiary = Color(0xFFFFFFFF);

  static const Color lightBackground = Color(0xFFF7F7F7);
  static const Color lightSurface = Color(0xFFFFFFFF);

  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);

  static const Color lightSurfaceContainerLow = Color(0xFFF9F9F9);

  static const Color lightSurfaceContainer = Color(0xFFF2F2F2);

  static const Color lightSurfaceContainerHigh = Color(0xFFEAEAEA);

  static const Color lightSurfaceContainerHighest = Color(0xFFE2E2E2);

  static const Color lightOnSurface = Color(0xFF171717);
  static const Color lightOnSurfaceVariant = Color(0xFF525252);

  static const Color lightOutline = Color(0xFF737373);
  static const Color lightOutlineVariant = Color(0xFFD4D4D4);

  static const Color lightError = Color(0xFFB42318);
  static const Color lightOnError = Color(0xFFFFFFFF);

  // ==========================================================================
  // DARK COLORS
  // ==========================================================================

  static const Color darkPrimary = Color(0xFFF5F5F5);
  static const Color darkOnPrimary = Color(0xFF171717);

  static const Color darkSecondary = Color(0xFFA3A3A3);
  static const Color darkOnSecondary = Color(0xFF171717);

  static const Color darkTertiary = Color(0xFF737373);
  static const Color darkOnTertiary = Color(0xFFFFFFFF);

  static const Color darkBackground = Color(0xFF0A0A0A);
  static const Color darkSurface = Color(0xFF111111);

  static const Color darkSurfaceContainerLowest = Color(0xFF080808);

  static const Color darkSurfaceContainerLow = Color(0xFF101010);

  static const Color darkSurfaceContainer = Color(0xFF171717);

  static const Color darkSurfaceContainerHigh = Color(0xFF1F1F1F);

  static const Color darkSurfaceContainerHighest = Color(0xFF262626);

  static const Color darkOnSurface = Color(0xFFF5F5F5);
  static const Color darkOnSurfaceVariant = Color(0xFFA3A3A3);

  static const Color darkOutline = Color(0xFF737373);
  static const Color darkOutlineVariant = Color(0xFF404040);

  static const Color darkError = Color(0xFFF97066);
  static const Color darkOnError = Color(0xFF410E0B);

  // ==========================================================================
  // SEMANTIC COLORS
  // ==========================================================================

  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color info = Color(0xFF2563EB);

  static const Color darkSuccess = Color(0xFF4ADE80);
  static const Color darkWarning = Color(0xFFFBBF24);
  static const Color darkInfo = Color(0xFF60A5FA);

  // ==========================================================================
  // LIGHT COLOR SCHEME
  // ==========================================================================

  static const ColorScheme lightColorScheme = ColorScheme(
    brightness: Brightness.light,

    primary: lightPrimary,
    onPrimary: lightOnPrimary,

    primaryContainer: Color(0xFFE5E5E5),
    onPrimaryContainer: Color(0xFF171717),

    secondary: lightSecondary,
    onSecondary: lightOnSecondary,

    secondaryContainer: Color(0xFFE5E5E5),
    onSecondaryContainer: Color(0xFF262626),

    tertiary: lightTertiary,
    onTertiary: lightOnTertiary,

    tertiaryContainer: Color(0xFFE5E5E5),
    onTertiaryContainer: Color(0xFF262626),

    error: lightError,
    onError: lightOnError,

    errorContainer: Color(0xFFFEE4E2),
    onErrorContainer: Color(0xFF7A271A),

    surface: lightSurface,
    onSurface: lightOnSurface,

    surfaceContainerLowest: lightSurfaceContainerLowest,
    surfaceContainerLow: lightSurfaceContainerLow,
    surfaceContainer: lightSurfaceContainer,
    surfaceContainerHigh: lightSurfaceContainerHigh,
    surfaceContainerHighest: lightSurfaceContainerHighest,

    onSurfaceVariant: lightOnSurfaceVariant,

    outline: lightOutline,
    outlineVariant: lightOutlineVariant,

    inverseSurface: Color(0xFF262626),
    onInverseSurface: Color(0xFFF5F5F5),

    inversePrimary: Color(0xFFD4D4D4),

    scrim: Color(0x66000000),
  );

  // ==========================================================================
  // DARK COLOR SCHEME
  // ==========================================================================

  static const ColorScheme darkColorScheme = ColorScheme(
    brightness: Brightness.dark,

    primary: darkPrimary,
    onPrimary: darkOnPrimary,

    primaryContainer: Color(0xFF262626),
    onPrimaryContainer: Color(0xFFF5F5F5),

    secondary: darkSecondary,
    onSecondary: darkOnSecondary,

    secondaryContainer: Color(0xFF262626),
    onSecondaryContainer: Color(0xFFE5E5E5),

    tertiary: darkTertiary,
    onTertiary: darkOnTertiary,

    tertiaryContainer: Color(0xFF262626),
    onTertiaryContainer: Color(0xFFE5E5E5),

    error: darkError,
    onError: darkOnError,

    errorContainer: Color(0xFF7A271A),
    onErrorContainer: Color(0xFFFEE4E2),

    surface: darkSurface,
    onSurface: darkOnSurface,

    surfaceContainerLowest: darkSurfaceContainerLowest,
    surfaceContainerLow: darkSurfaceContainerLow,
    surfaceContainer: darkSurfaceContainer,
    surfaceContainerHigh: darkSurfaceContainerHigh,
    surfaceContainerHighest: darkSurfaceContainerHighest,

    onSurfaceVariant: darkOnSurfaceVariant,

    outline: darkOutline,
    outlineVariant: darkOutlineVariant,

    inverseSurface: Color(0xFFE5E5E5),
    onInverseSurface: Color(0xFF171717),

    inversePrimary: Color(0xFF404040),

    scrim: Color(0x99000000),
  );

  // ==========================================================================
  // TEXT THEME
  // ==========================================================================

  static TextTheme _textTheme(Brightness brightness) {
    final Color primary = brightness == Brightness.light
        ? lightOnSurface
        : darkOnSurface;

    final Color secondary = brightness == Brightness.light
        ? lightOnSurfaceVariant
        : darkOnSurfaceVariant;

    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 36,
        height: 1.1,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.2,
        color: primary,
      ),

      displayMedium: TextStyle(
        fontSize: 32,
        height: 1.15,
        fontWeight: FontWeight.w700,
        letterSpacing: -1,
        color: primary,
      ),

      displaySmall: TextStyle(
        fontSize: 28,
        height: 1.2,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        color: primary,
      ),

      headlineLarge: TextStyle(
        fontSize: 26,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: primary,
      ),

      headlineMedium: TextStyle(
        fontSize: 22,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: primary,
      ),

      headlineSmall: TextStyle(
        fontSize: 20,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: primary,
      ),

      titleLarge: TextStyle(
        fontSize: 18,
        height: 1.3,
        fontWeight: FontWeight.w600,
        color: primary,
      ),

      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: primary,
      ),

      titleSmall: TextStyle(
        fontSize: 14,
        height: 1.35,
        fontWeight: FontWeight.w600,
        color: primary,
      ),

      bodyLarge: TextStyle(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: primary,
      ),

      bodyMedium: TextStyle(
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: primary,
      ),

      bodySmall: TextStyle(
        fontSize: 12,
        height: 1.4,
        fontWeight: FontWeight.w400,
        color: secondary,
      ),

      labelLarge: TextStyle(
        fontSize: 14,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: primary,
      ),

      labelMedium: TextStyle(
        fontSize: 12,
        height: 1.25,
        fontWeight: FontWeight.w600,
        color: secondary,
      ),

      labelSmall: TextStyle(
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w600,
        color: secondary,
      ),
    );
  }

  // ==========================================================================
  // ICON THEME
  // ==========================================================================

  static IconThemeData _iconTheme(Brightness brightness) {
    final color = brightness == Brightness.light
        ? lightOnSurface
        : darkOnSurface;

    return IconThemeData(color: color, size: 22);
  }

  // ==========================================================================
  // INPUT DECORATION
  // ==========================================================================

  static InputDecorationTheme _inputDecorationTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerLowest,

      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),

      border: const OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(width: borderWidth),
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(
          color: scheme.outlineVariant,
          width: borderWidth,
        ),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(color: scheme.primary, width: borderWidthStrong),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(color: scheme.error, width: borderWidth),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(color: scheme.error, width: borderWidthStrong),
      ),

      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        borderSide: BorderSide(
          color: scheme.outlineVariant,
          width: borderWidth,
        ),
      ),

      labelStyle: TextStyle(color: scheme.onSurfaceVariant),

      hintStyle: TextStyle(color: scheme.onSurfaceVariant),

      floatingLabelStyle: TextStyle(
        color: scheme.primary,
        fontWeight: FontWeight.w600,
      ),

      errorStyle: TextStyle(
        color: scheme.error,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  // ==========================================================================
  // BUTTON THEMES
  // ==========================================================================

  static FilledButtonThemeData _filledButtonTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),

        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),

        elevation: elevationNone,

        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,

        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedButtonTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),

        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),

        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),

        side: BorderSide(color: scheme.outline, width: borderWidth),

        foregroundColor: scheme.onSurface,

        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  static TextButtonThemeData _textButtonTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 40),

        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),

        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),

        foregroundColor: scheme.primary,

        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  // ==========================================================================
  // CARD THEME
  // ==========================================================================

  static CardThemeData _cardTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return CardThemeData(
      margin: EdgeInsets.zero,

      elevation: elevationNone,

      color: scheme.surface,

      surfaceTintColor: Colors.transparent,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        side: BorderSide(color: scheme.outlineVariant, width: borderWidth),
      ),
    );
  }

  // ==========================================================================
  // DIALOG THEME
  // ==========================================================================

  static DialogThemeData _dialogTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return DialogThemeData(
      backgroundColor: scheme.surface,

      surfaceTintColor: Colors.transparent,

      elevation: elevationMedium,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusMd),
        side: BorderSide(color: scheme.outlineVariant, width: borderWidth),
      ),

      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),

      contentTextStyle: TextStyle(
        fontSize: 14,
        height: 1.45,
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  // ==========================================================================
  // APP BAR
  // ==========================================================================

  static AppBarTheme _appBarTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,

      elevation: elevationNone,

      scrolledUnderElevation: elevationNone,

      surfaceTintColor: Colors.transparent,

      centerTitle: true,

      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),

      iconTheme: IconThemeData(color: scheme.onSurface, size: 22),

      actionsIconTheme: IconThemeData(color: scheme.onSurface, size: 22),
    );
  }

  // ==========================================================================
  // DIVIDER
  // ==========================================================================

  static DividerThemeData _dividerTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return DividerThemeData(
      color: scheme.outlineVariant,
      thickness: 1,
      space: 1,
    );
  }

  // ==========================================================================
  // LIST TILE
  // ==========================================================================

  static ListTileThemeData _listTileTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),

      minVerticalPadding: 8,

      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),

      iconColor: scheme.onSurfaceVariant,

      textColor: scheme.onSurface,

      tileColor: Colors.transparent,

      selectedTileColor: scheme.surfaceContainerHighest,

      titleTextStyle: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: scheme.onSurface,
      ),

      subtitleTextStyle: TextStyle(
        fontSize: 12,
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  // ==========================================================================
  // SWITCH
  // ==========================================================================

  static SwitchThemeData _switchTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return SwitchThemeData(
      thumbIcon: WidgetStateProperty.resolveWith<Icon?>((states) {
        if (states.contains(WidgetState.selected)) {
          return const Icon(Icons.check, size: 14);
        }

        return null;
      }),

      trackOutlineWidth: const WidgetStatePropertyAll(1),

      trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }

        return scheme.outline;
      }),

      thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.onPrimary;
        }

        return scheme.outline;
      }),

      trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }

        return scheme.surfaceContainerHighest;
      }),
    );
  }

  // ==========================================================================
  // CHECKBOX
  // ==========================================================================

  static CheckboxThemeData _checkboxTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return CheckboxThemeData(
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),

      side: BorderSide(color: scheme.outline, width: borderWidth),

      fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }

        return Colors.transparent;
      }),

      checkColor: WidgetStatePropertyAll(scheme.onPrimary),
    );
  }

  // ==========================================================================
  // RADIO
  // ==========================================================================

  static RadioThemeData _radioTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) {
          return scheme.primary;
        }

        return scheme.outline;
      }),
    );
  }

  // ==========================================================================
  // TOOLTIP
  // ==========================================================================

  static TooltipThemeData _tooltipTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return TooltipThemeData(
      decoration: BoxDecoration(
        color: scheme.inverseSurface,
        borderRadius: BorderRadius.circular(radiusMd),
      ),

      textStyle: TextStyle(color: scheme.onInverseSurface, fontSize: 12),

      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    );
  }

  // ==========================================================================
  // SNACKBAR
  // ==========================================================================

  static SnackBarThemeData _snackBarTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return SnackBarThemeData(
      behavior: SnackBarBehavior.floating,

      backgroundColor: scheme.inverseSurface,

      contentTextStyle: TextStyle(
        color: scheme.onInverseSurface,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),

      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),

      elevation: elevationMedium,

      insetPadding: const EdgeInsets.all(16),

      actionTextColor: scheme.inversePrimary,
    );
  }

  // ==========================================================================
  // DROPDOWN
  // ==========================================================================

  static DropdownMenuThemeData _dropdownMenuTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return DropdownMenuThemeData(
      inputDecorationTheme: _inputDecorationTheme(brightness),

      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(scheme.surface),

        elevation: const WidgetStatePropertyAll(elevationMedium),

        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
        ),

        side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),
      ),
    );
  }

  // ==========================================================================
  // MENU
  // ==========================================================================

  static MenuThemeData _menuTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return MenuThemeData(
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(scheme.surface),

        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),

        elevation: const WidgetStatePropertyAll(elevationMedium),

        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
        ),

        side: WidgetStatePropertyAll(BorderSide(color: scheme.outlineVariant)),

        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: 4),
        ),
      ),
    );
  }

  // ==========================================================================
  // PROGRESS INDICATOR
  // ==========================================================================

  static ProgressIndicatorThemeData _progressIndicatorTheme(
    Brightness brightness,
  ) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return ProgressIndicatorThemeData(
      color: scheme.primary,
      linearTrackColor: scheme.surfaceContainerHighest,
      circularTrackColor: scheme.surfaceContainerHighest,
    );
  }

  // ==========================================================================
  // TAB BAR
  // ==========================================================================

  static TabBarThemeData _tabBarTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return TabBarThemeData(
      dividerColor: scheme.outlineVariant,

      indicatorColor: scheme.primary,

      indicatorSize: TabBarIndicatorSize.tab,

      labelColor: scheme.onSurface,

      unselectedLabelColor: scheme.onSurfaceVariant,

      labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),

      unselectedLabelStyle: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  // ==========================================================================
  // NAVIGATION BAR
  // ==========================================================================

  static NavigationBarThemeData _navigationBarTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return NavigationBarThemeData(
      height: 64,

      backgroundColor: scheme.surface,

      elevation: elevationNone,

      indicatorColor: scheme.surfaceContainerHighest,

      indicatorShape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusMd),
      ),

      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
        final selected = states.contains(WidgetState.selected);

        return TextStyle(
          fontSize: 11,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? scheme.onSurface : scheme.onSurfaceVariant,
        );
      }),
    );
  }

  // ==========================================================================
  // FLOATING ACTION BUTTON
  // ==========================================================================

  static FloatingActionButtonThemeData _floatingActionButtonTheme(
    Brightness brightness,
  ) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return FloatingActionButtonThemeData(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,

      elevation: elevationNone,

      focusElevation: elevationNone,

      hoverElevation: elevationLow,

      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusMd)),
    );
  }

  // ==========================================================================
  // SCROLLBAR
  // ==========================================================================

  static ScrollbarThemeData _scrollbarTheme(Brightness brightness) {
    final scheme = brightness == Brightness.light
        ? lightColorScheme
        : darkColorScheme;

    return ScrollbarThemeData(
      thumbColor: WidgetStatePropertyAll(scheme.outline),

      trackColor: WidgetStatePropertyAll(scheme.surfaceContainerHighest),

      radius: const Radius.circular(radiusSm),

      thickness: const WidgetStatePropertyAll(6),

      minThumbLength: 48,
    );
  }

  // ==========================================================================
  // LIGHT THEME
  // ==========================================================================

  static ThemeData get light {
    return _buildTheme(
      brightness: Brightness.light,
      colorScheme: lightColorScheme,
    );
  }

  // ==========================================================================
  // DARK THEME
  // ==========================================================================

  static ThemeData get dark {
    return _buildTheme(
      brightness: Brightness.dark,
      colorScheme: darkColorScheme,
    );
  }

  // ==========================================================================
  // THEME BUILDER
  // ==========================================================================

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
  }) {
    return ThemeData(
      useMaterial3: true,

      brightness: brightness,

      colorScheme: colorScheme,

      scaffoldBackgroundColor: colorScheme.surface,

      canvasColor: colorScheme.surface,

      fontFamily: 'Inter',

      textTheme: _textTheme(brightness),

      iconTheme: _iconTheme(brightness),

      primaryIconTheme: _iconTheme(brightness),

      appBarTheme: _appBarTheme(brightness),

      cardTheme: _cardTheme(brightness),

      dialogTheme: _dialogTheme(brightness),

      inputDecorationTheme: _inputDecorationTheme(brightness),

      filledButtonTheme: _filledButtonTheme(brightness),

      outlinedButtonTheme: _outlinedButtonTheme(brightness),

      textButtonTheme: _textButtonTheme(brightness),

      dividerTheme: _dividerTheme(brightness),

      listTileTheme: _listTileTheme(brightness),

      switchTheme: _switchTheme(brightness),

      checkboxTheme: _checkboxTheme(brightness),

      radioTheme: _radioTheme(brightness),

      tooltipTheme: _tooltipTheme(brightness),

      snackBarTheme: _snackBarTheme(brightness),

      dropdownMenuTheme: _dropdownMenuTheme(brightness),

      menuTheme: _menuTheme(brightness),

      progressIndicatorTheme: _progressIndicatorTheme(brightness),

      tabBarTheme: _tabBarTheme(brightness),

      navigationBarTheme: _navigationBarTheme(brightness),

      floatingActionButtonTheme: _floatingActionButtonTheme(brightness),

      scrollbarTheme: _scrollbarTheme(brightness),

      visualDensity: VisualDensity.standard,

      splashFactory: InkRipple.splashFactory,

      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
