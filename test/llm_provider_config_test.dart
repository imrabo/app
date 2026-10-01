import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imrabo/core/llm/llm_client_resolver.dart';
import 'package:imrabo/core/llm/llm_configuration.dart';
import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';

void main() {
  test('all configured providers resolve to the compatible chat client', () {
    final resolver = LlmClientResolver(dio: Dio());

    for (final provider in LlmProviderType.values) {
      expect(
        () => resolver.resolve(
          LlmConfiguration(
            provider: provider,
            baseUrl: provider == LlmProviderType.openai
                ? 'https://api.openai.com/v1'
                : 'http://localhost:1234/v1',
            model: 'test-model',
            apiKey: provider == LlmProviderType.openai ? 'secret' : null,
          ),
        ),
        returnsNormally,
      );
    }
  });

  test('OpenAI configuration requires an API key', () {
    final resolver = LlmClientResolver(dio: Dio());

    expect(
      () => resolver.resolve(
        const LlmConfiguration(
          provider: LlmProviderType.openai,
          baseUrl: 'https://api.openai.com/v1',
          model: 'gpt-4o-mini',
        ),
      ),
      throwsStateError,
    );
  });

  test('connection check requests models with a bearer API key', () async {
    final adapter = _RecordingAdapter();
    final dio = Dio()..httpClientAdapter = adapter;
    final client = LlmClientResolver(dio: dio).resolve(
      const LlmConfiguration(
        provider: LlmProviderType.openai,
        baseUrl: 'https://api.openai.com/v1/',
        model: 'gpt-4o-mini',
        apiKey: 'test-secret',
      ),
    );

    await client.testConnection();

    expect(adapter.lastRequest?.uri.path, '/v1/models');
    expect(adapter.lastRequest?.headers['Authorization'], 'Bearer test-secret');
  });
}

class _RecordingAdapter implements HttpClientAdapter {
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      '{"data":[]}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
