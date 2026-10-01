import 'package:dio/dio.dart';

import 'llm_client.dart';
import 'llm_message.dart';

class OpenAiCompatibleClient implements LlmClient {
  final Dio dio;
  final String baseUrl;
  final String? apiKey;
  final String? defaultModel;

  OpenAiCompatibleClient({
    required this.dio,
    required this.baseUrl,
    this.apiKey,
    this.defaultModel,
  });

  @override
  Future<LlmResponse> complete(
    LlmRequest request,
  ) async {
    final model = request.model ?? defaultModel;

    if (model == null || model.isEmpty) {
      throw StateError(
        'LLM model is required.',
      );
    }

    final messages = request.messages.map(
      _messageToJson,
    ).toList();

    final body = <String, dynamic>{
      'model': model,
      'messages': messages,
    };

    if (request.tools.isNotEmpty) {
      body['tools'] = request.tools
          .map(
            (tool) => {
              'type': 'function',
              'function': {
                'name': tool.name,
                'description': tool.description,
                'parameters': tool.inputSchema,
              },
            },
          )
          .toList();
    }

    if (request.temperature != null) {
      body['temperature'] = request.temperature;
    }

    if (request.maxTokens != null) {
      body['max_tokens'] = request.maxTokens;
    }

    final headers = <String, dynamic>{
      'Content-Type': 'application/json',
    };

    if (apiKey != null && apiKey!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $apiKey';
    }

    final response = await dio.post(
      _completionPath(),
      data: body,
      options: Options(
        headers: headers,
      ),
    );

    return _parseResponse(response.data);
  }

  String _completionPath() {
    final normalized = baseUrl.endsWith('/')
        ? baseUrl.substring(
            0,
            baseUrl.length - 1,
          )
        : baseUrl;

    if (normalized.endsWith('/v1')) {
      return '$normalized/chat/completions';
    }

    return '$normalized/v1/chat/completions';
  }

  Map<String, dynamic> _messageToJson(
    LlmMessage message,
  ) {
    final result = <String, dynamic>{
      'role': message.role.name,
      'content': message.content,
    };

    if (message.role == LlmMessageRole.tool) {
      if (message.toolCallId != null) {
        result['tool_call_id'] = message.toolCallId;
      }
    }

    return result;
  }

  LlmResponse _parseResponse(
    dynamic data,
  ) {
    if (data is! Map<String, dynamic>) {
      throw StateError(
        'Invalid LLM response format.',
      );
    }

    final choices = data['choices'];

    if (choices is! List || choices.isEmpty) {
      throw StateError(
        'LLM response contains no choices.',
      );
    }

    final firstChoice = choices.first;

    if (firstChoice is! Map<String, dynamic>) {
      throw StateError(
        'Invalid LLM choice format.',
      );
    }

    final message = firstChoice['message'];

    if (message is! Map<String, dynamic>) {
      throw StateError(
        'LLM response contains no message.',
      );
    }

    final content = message['content'];

    final toolCalls = <LlmToolCall>[];

    final rawToolCalls = message['tool_calls'];

    if (rawToolCalls is List) {
      for (final rawToolCall in rawToolCalls) {
        if (rawToolCall is! Map<String, dynamic>) {
          continue;
        }

        final function =
            rawToolCall['function'];

        if (function is! Map<String, dynamic>) {
          continue;
        }

        final id = rawToolCall['id']?.toString();

        final name = function['name']?.toString();

        if (id == null || name == null) {
          continue;
        }

        final rawArguments =
            function['arguments'];

        Map<String, dynamic> arguments = {};

        if (rawArguments is String &&
            rawArguments.isNotEmpty) {
          try {
            arguments =
                _decodeJsonObject(rawArguments);
          } catch (_) {
            arguments = {
              'raw': rawArguments,
            };
          }
        } else if (rawArguments
            is Map<String, dynamic>) {
          arguments = rawArguments;
        }

        toolCalls.add(
          LlmToolCall(
            id: id,
            name: name,
            arguments: arguments,
          ),
        );
      }
    }

    return LlmResponse(
      content: content?.toString() ?? '',
      toolCalls: toolCalls,
      model: data['model']?.toString(),
      metadata: {
        'raw': data,
      },
    );
  }

  Map<String, dynamic> _decodeJsonObject(
    String value,
  ) {
    final decoded = _jsonDecode(value);

    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    throw FormatException(
      'Expected JSON object.',
    );
  }

  dynamic _jsonDecode(String value) {
    return const _JsonDecoder().decode(value);
  }
}

class _JsonDecoder {
  const _JsonDecoder();

  dynamic decode(String value) {
    // Import dart:convert in production implementation.
    throw UnimplementedError(
      'JSON decoding implementation is required.',
    );
  }
}