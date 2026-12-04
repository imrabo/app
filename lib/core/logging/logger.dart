import 'package:flutter/foundation.dart';

import 'log_event.dart';

class Logger {
  const Logger._();

  void log(LogEvent event) {
    final metadata = event.metadata.isEmpty ? '' : ' ${event.metadata}';

    if (kDebugMode) {
      print(
        '[${event.level.name.toUpperCase()}] '
        '${event.timestamp.toIso8601String()} '
        '${event.message}$metadata',
      );
    }
  }

  void debug(String message, {Map<String, dynamic> metadata = const {}}) {
    log(
      LogEvent(
        level: LogLevel.debug,
        message: message,
        timestamp: DateTime.now(),
        metadata: metadata,
      ),
    );
  }

  void info(String message, {Map<String, dynamic> metadata = const {}}) {
    log(
      LogEvent(
        level: LogLevel.info,
        message: message,
        timestamp: DateTime.now(),
        metadata: metadata,
      ),
    );
  }

  void warning(String message, {Map<String, dynamic> metadata = const {}}) {
    log(
      LogEvent(
        level: LogLevel.warning,
        message: message,
        timestamp: DateTime.now(),
        metadata: metadata,
      ),
    );
  }

  void error(String message, {Map<String, dynamic> metadata = const {}}) {
    log(
      LogEvent(
        level: LogLevel.error,
        message: message,
        timestamp: DateTime.now(),
        metadata: metadata,
      ),
    );
  }
}

const logger = Logger._();
