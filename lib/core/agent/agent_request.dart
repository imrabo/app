class AgentRequest {
  final String id;
  final String message;
  final String? conversationId;
  final Map<String, dynamic> metadata;

  const AgentRequest({
    required this.id,
    required this.message,
    this.conversationId,
    this.metadata = const {},
  });
}
