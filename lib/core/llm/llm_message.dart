enum LlmMessageRole {
  system,
  user,
  assistant,
  tool,
}

class LlmMessage {
  final LlmMessageRole role;
  final String content;
  final String? toolCallId;
  final String? toolName;
  final Map<String, dynamic>? toolArguments;
  final Map<String, dynamic> metadata;

  const LlmMessage({
    required this.role,
    required this.content,
    this.toolCallId,
    this.toolName,
    this.toolArguments,
    this.metadata = const {},
  });

  factory LlmMessage.system(String content) {
    return LlmMessage(
      role: LlmMessageRole.system,
      content: content,
    );
  }

  factory LlmMessage.user(String content) {
    return LlmMessage(
      role: LlmMessageRole.user,
      content: content,
    );
  }

  factory LlmMessage.assistant(
    String content, {
    String? toolCallId,
    String? toolName,
    Map<String, dynamic>? toolArguments,
  }) {
    return LlmMessage(
      role: LlmMessageRole.assistant,
      content: content,
      toolCallId: toolCallId,
      toolName: toolName,
      toolArguments: toolArguments,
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