class AgentResponse {
  final String requestId;
  final String content;
  final List<AgentToolExecution> executions;
  final Map<String, dynamic> metadata;

  const AgentResponse({
    required this.requestId,
    required this.content,
    this.executions = const [],
    this.metadata = const {},
  });
}

class AgentToolExecution {
  final String capabilityId;
  final Map<String, dynamic> arguments;
  final dynamic result;
  final bool success;
  final String? error;
  final DateTime startedAt;
  final DateTime completedAt;

  const AgentToolExecution({
    required this.capabilityId,
    required this.arguments,
    this.result,
    required this.success,
    this.error,
    required this.startedAt,
    required this.completedAt,
  });
}
