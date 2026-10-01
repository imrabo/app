enum LogLevel {
  debug,
  info,
  warning,
  error,
}

class LogEvent {
  final LogLevel level;
  final String message;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  const LogEvent({
    required this.level,
    required this.message,
    required this.timestamp,
    this.metadata = const {},
  });
}