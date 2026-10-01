class ActivityState {
  final String id;
  final String title;
  final String? subtitle;
  final double? progress;
  final bool isOngoing;
  final Map<String, dynamic> metadata;

  const ActivityState({
    required this.id,
    required this.title,
    this.subtitle,
    this.progress,
    this.isOngoing = true,
    this.metadata = const {},
  });
}

abstract interface class ActivityService {
  Future<void> initialize();

  Future<void> start(ActivityState state);

  Future<void> update(ActivityState state);

  Future<void> stop(String id);

  Future<void> stopAll();
}

class InMemoryActivityService implements ActivityService {
  final Map<String, ActivityState> _activities = {};

  @override
  Future<void> initialize() async {}

  @override
  Future<void> start(ActivityState state) async {
    _activities[state.id] = state;
  }

  @override
  Future<void> update(ActivityState state) async {
    _activities[state.id] = state;
  }

  @override
  Future<void> stop(String id) async {
    _activities.remove(id);
  }

  @override
  Future<void> stopAll() async {
    _activities.clear();
  }

  List<ActivityState> get activities => List.unmodifiable(_activities.values);
}
