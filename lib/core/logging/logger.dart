import 'log_event.dart';

abstract interface class Logger {
  Future<void> log(
    LogEvent event,
  );

  Future<void> debug(
    String message, {
    Map<String, dynamic> metadata,
  });

  Future<void> info(
    String message, {
    Map<String, dynamic> metadata,
  });

  Future<void> warning(
    String message, {
    Map<String, dynamic> metadata,
  });

  Future<void> error(
    String message, {
    Map<String, dynamic> metadata,
  });
}

class ConsoleLogger implements Logger {
  const ConsoleLogger();

  @override
  Future<void> log(LogEvent event) async {
    final metadata = event.metadata.isEmpty
        ? ''
        : ' ${event.metadata}';

    // ignore: avoid_print
    print(
      '[${event.level.name.toUpperCase()}] '
      '${event.timestamp.toIso8601String()} '
      '${event.message}$metadata',
    );
  }

  @override
  Future<void> debug(
    String message, {
    Map<String, dynamic> metadata = const {},
  }) {
    return log(
      LogEvent(
        level: LogLevel.debug,
        message: message,
        timestamp: DateTime.now(),
        metadata: metadata,
      ),
    );
  }

  @override
  Future<void> info(
    String message, {
    Map<String, dynamic> metadata = const {},
  }) {
    return log(
      LogEvent(
        level: LogLevel.info,
        message: message,
        timestamp: DateTime.now(),
        metadata: metadata,
      ),
    );
  }

  @override
  Future<void> warning(
    String message, {
    Map<String, dynamic> metadata = const {},
  }) {
    return log(
      LogEvent(
        level: LogLevel.warning,
        message: message,
        timestamp: DateTime.now(),
        metadata: metadata,
      ),
    );
  }

  @override
  Future<void> error(
    String message, {
    Map<String, dynamic> metadata = const {},
  }) {
    return log(
      LogEvent(
        level: LogLevel.error,
        message: message,
        timestamp: DateTime.now(),
        metadata: metadata,
      ),
    );
  }
}