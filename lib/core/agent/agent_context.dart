import '../llm/llm_message.dart';

class AgentContext {
  final List<LlmMessage> messages;
  final Map<String, dynamic> metadata;

  const AgentContext({
    this.messages = const [],
    this.metadata = const {},
  });

  AgentContext addMessage(
    LlmMessage message,
  ) {
    return AgentContext(
      messages: [
        ...messages,
        message,
      ],
      metadata: metadata,
    );
  }
}