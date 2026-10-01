import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:imrabo/core/llm/llm_configuration.dart';

import '../llm_client.dart';
import '../llm_message.dart';

/// Client for OpenAI-compatible chat completion APIs.
///
/// Supports providers exposing the standard:
///
/// POST /v1/chat/completions
///
/// API shape.
class OpenAiCompatibleClient implements LlmClient {
  final Dio dio;
  final LlmConfiguration configuration;

  OpenAiCompatibleClient({required this.dio, required this.configuration});

  @override
  Future<LlmResponse> complete(LlmRequest request) async {
    final model = request.model ?? configuration.model;

    if (model.trim().isEmpty) {
      throw StateError('LLM model is required.');
    }

    final body = <String, dynamic>{
      'model': model,
      'messages': request.messages.map(_messageToJson).toList(),
    };

    if (request.tools.isNotEmpty) {
      body['tools'] = request.tools.map(_toolToJson).toList();
    }

    if (request.temperature != null) {
      body['temperature'] = request.temperature;
    }

    if (request.maxTokens != null) {
      body['max_tokens'] = request.maxTokens;
    }

    final headers = <String, dynamic>{'Content-Type': 'application/json'};

    if (configuration.apiKey != null &&
        configuration.apiKey!.trim().isNotEmpty) {
      headers['Authorization'] = 'Bearer ${configuration.apiKey}';
    }

    final response = await dio.post(
      _completionPath(configuration.baseUrl),
      data: body,
      options: Options(headers: headers),
    );

    return _parseResponse(response.data);
  }

  @override
  Future<void> testConnection() async {
    await dio.get(
      _modelsPath(configuration.baseUrl),
      options: Options(headers: _headers),
    );
  }

  Map<String, dynamic> get _headers {
    final headers = <String, dynamic>{'Content-Type': 'application/json'};
    final apiKey = configuration.apiKey?.trim();
    if (apiKey != null && apiKey.isNotEmpty) {
      headers['Authorization'] = 'Bearer $apiKey';
    }
    return headers;
  }

  String _completionPath(String baseUrl) {
    final normalized = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');

    if (normalized.endsWith('/v1/chat/completions') ||
        normalized.endsWith('/chat/completions')) {
      return normalized;
    }
    if (normalized.endsWith('/v1')) {
      return '$normalized/chat/completions';
    }

    return '$normalized/v1/chat/completions';
  }

  String _modelsPath(String baseUrl) {
    final normalized = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
    if (normalized.endsWith('/v1/models') || normalized.endsWith('/models')) {
      return normalized;
    }
    if (normalized.endsWith('/v1')) {
      return '$normalized/models';
    }
    return '$normalized/v1/models';
  }

  Map<String, dynamic> _messageToJson(LlmMessage message) {
    final result = <String, dynamic>{
      'role': message.role.name,
      'content': message.content,
    };

    if (message.toolCallId != null) {
      result['tool_call_id'] = message.toolCallId;
    }
    if (message.toolName != null) {
      result['name'] = message.toolName;
    }
    if (message.toolCalls.isNotEmpty) {
      result['tool_calls'] = message.toolCalls;
    }

    return result;
  }

  Map<String, dynamic> _toolToJson(LlmTool tool) {
    return {
      'type': 'function',
      'function': {
        'name': tool.name,
        'description': tool.description,
        'parameters': tool.inputSchema,
      },
    };
  }

  LlmResponse _parseResponse(dynamic data) {
    if (data is! Map) {
      throw StateError('Invalid LLM response format.');
    }

    final json = Map<String, dynamic>.from(data);

    final choices = json['choices'];

    if (choices is! List || choices.isEmpty) {
      throw StateError('LLM response contains no choices.');
    }

    final firstChoice = choices.first;

    if (firstChoice is! Map) {
      throw StateError('Invalid LLM choice format.');
    }

    final choice = Map<String, dynamic>.from(firstChoice);

    final message = choice['message'];

    if (message is! Map) {
      throw StateError('LLM response contains no message.');
    }

    final messageMap = Map<String, dynamic>.from(message);

    final content = messageMap['content'];

    final toolCalls = <LlmToolCall>[];

    final rawToolCalls = messageMap['tool_calls'];

    if (rawToolCalls is List) {
      for (final rawToolCall in rawToolCalls) {
        if (rawToolCall is! Map) {
          continue;
        }

        final toolCall = Map<String, dynamic>.from(rawToolCall);

        final function = toolCall['function'];

        if (function is! Map) {
          continue;
        }

        final functionMap = Map<String, dynamic>.from(function);

        final id = toolCall['id']?.toString();
        final name = functionMap['name']?.toString();

        if (id == null || id.isEmpty) {
          continue;
        }

        if (name == null || name.isEmpty) {
          continue;
        }

        final arguments = _decodeArguments(functionMap['arguments']);

        toolCalls.add(LlmToolCall(id: id, name: name, arguments: arguments));
      }
    }

    return LlmResponse(
      content: content?.toString() ?? '',
      toolCalls: toolCalls,
      model: json['model']?.toString(),
      metadata: {'raw': json},
    );
  }

  Map<String, dynamic> _decodeArguments(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    if (value is! String || value.trim().isEmpty) {
      return const {};
    }

    try {
      final decoded = jsonDecode(value);

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      return {'raw': value};
    } catch (_) {
      return {'raw': value};
    }
  }
}
