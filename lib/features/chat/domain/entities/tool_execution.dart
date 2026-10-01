class ToolExecution {
  final String id;
  final String conversationId;
  final String messageId;
  final String toolName;
  final Map<String, dynamic> arguments;
  final dynamic result;
  final String? error;
  final DateTime startedAt;
  final DateTime? completedAt;

  const ToolExecution({
    required this.id,
    required this.conversationId,
    required this.messageId,
    required this.toolName,
    required this.arguments,
    this.result,
    this.error,
    required this.startedAt,
    this.completedAt,
  });

  bool get isCompleted => completedAt != null;

  bool get hasError => error != null;
}
