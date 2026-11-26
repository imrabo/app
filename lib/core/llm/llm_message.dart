enum LlmMessageRole {
  system,
  user,
  assistant,
  tool,
}

class LlmMessage {
  final LlmMessageRole role;
  final dynamic content;
  final String? toolCallId;
  final String? toolName;
  final Map<String, dynamic>? toolArguments;
  final List<Map<String, dynamic>> toolCalls;
  final Map<String, dynamic> metadata;

  const LlmMessage({
    required this.role,
    required this.content,
    this.toolCallId,
    this.toolName,
    this.toolArguments,
    this.toolCalls = const [],
    this.metadata = const {},
  });

  factory LlmMessage.system(String content) {
    return LlmMessage(
      role: LlmMessageRole.system,
      content: content,
    );
  }

  factory LlmMessage.user(dynamic content) {
    return LlmMessage(
      role: LlmMessageRole.user,
      content: content,
    );
  }

  factory LlmMessage.assistant(
    String content, {
    List<Map<String, dynamic>> toolCalls = const [],
  }) {
    return LlmMessage(
      role: LlmMessageRole.assistant,
      content: content,
      toolCalls: toolCalls,
    );
  }

  factory LlmMessage.tool({
    required String content,
    required String toolCallId,
    String? toolName,
  }) {
    return LlmMessage(
      role: LlmMessageRole.tool,
      content: content,
      toolCallId: toolCallId,
      toolName: toolName,
    );
  }
}