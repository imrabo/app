enum ScheduleType { once, interval, daily, weekly }

class ScheduledTask {
  final String id;
  final String name;
  final ScheduleType type;
  final DateTime? runAt;
  final Duration? interval;
  final Map<String, dynamic> payload;
  final bool enabled;

  const ScheduledTask({
    required this.id,
    required this.name,
    required this.type,
    this.runAt,
    this.interval,
    this.payload = const {},
    this.enabled = true,
  });
}

abstract interface class SchedulerService {
  Future<void> initialize();

  Future<void> schedule(ScheduledTask task);

  Future<void> cancel(String taskId);

  Future<void> enable(String taskId);

  Future<void> disable(String taskId);

  Future<List<ScheduledTask>> getTasks();

  Future<ScheduledTask?> getTask(String taskId);
}
