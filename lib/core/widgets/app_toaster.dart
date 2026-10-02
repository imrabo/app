import 'package:flutter/material.dart';

enum AppToastType {
  success,
  error,
  warning,
  info,
}

class AppToast {
  AppToast._();

  static void show(
    BuildContext context,
    String message, {
    AppToastType type = AppToastType.info,
    Duration duration = const Duration(seconds: 3),
  }) {
    if (!context.mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                _icon(type),
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          duration: duration,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: _backgroundColor(
            context,
            type,
          ),
        ),
      );
  }

  static void success(
    BuildContext context,
    String message,
  ) {
    show(
      context,
      message,
      type: AppToastType.success,
    );
  }

  static void error(
    BuildContext context,
    String message,
  ) {
    show(
      context,
      message,
      type: AppToastType.error,
    );
  }

  static void warning(
    BuildContext context,
    String message,
  ) {
    show(
      context,
      message,
      type: AppToastType.warning,
    );
  }

  static void info(
    BuildContext context,
    String message,
  ) {
    show(
      context,
      message,
      type: AppToastType.info,
    );
  }

  static IconData _icon(AppToastType type) {
    switch (type) {
      case AppToastType.success:
        return Icons.check_circle_outline;

      case AppToastType.error:
        return Icons.error_outline;

      case AppToastType.warning:
        return Icons.warning_amber_outlined;

      case AppToastType.info:
        return Icons.info_outline;
    }
  }

  static Color _backgroundColor(
    BuildContext context,
    AppToastType type,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (type) {
      case AppToastType.success:
        return Colors.green.shade700;

      case AppToastType.error:
        return colorScheme.error;

      case AppToastType.warning:
        return Colors.orange.shade800;

      case AppToastType.info:
        return colorScheme.inverseSurface;
    }
  }
}