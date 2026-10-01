import 'llm_message.dart';
import 'llm_tool.dart';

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

abstract interface class LlmClient {
  Future<LlmResponse> complete(
    LlmRequest request,
  );
}