import 'llm_message.dart';

/// Describes a tool that can be exposed to an LLM.
class LlmTool {
  final String name;
  final String description;
  final Map<String, dynamic> inputSchema;

  const LlmTool({
    required this.name,
    required this.description,
    this.inputSchema = const {},
  });
}

/// Request sent to an LLM provider.
class LlmRequest {
  final List<LlmMessage> messages;
  final List<LlmTool> tools;
  final String? model;
  final double? temperature;
  final int? maxTokens;
  final Map<String, dynamic> metadata;

  const LlmRequest({
    required this.messages,
    this.tools = const [],
    this.model,
    this.temperature,
    this.maxTokens,
    this.metadata = const {},
  });
}

/// Represents a tool call requested by the LLM.
class LlmToolCall {
  final String id;
  final String name;
  final Map<String, dynamic> arguments;

  const LlmToolCall({
    required this.id,
    required this.name,
    required this.arguments,
  });
}

/// Response returned by an LLM provider.
class LlmResponse {
  final String content;
  final List<LlmToolCall> toolCalls;
  final String? model;
  final Map<String, dynamic> metadata;

  const LlmResponse({
    this.content = '',
    this.toolCalls = const [],
    this.model,
    this.metadata = const {},
  });

  bool get hasToolCalls => toolCalls.isNotEmpty;
}

/// Common interface for all LLM providers.
abstract interface class LlmClient {
  Future<LlmResponse> complete(LlmRequest request);

  Future<void> testConnection();
}
