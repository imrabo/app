import 'package:dio/dio.dart';
import 'package:imrabo/core/llm/providers/openai_compatible_client.dart';
import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';

import 'llm_client.dart';
import 'llm_configuration.dart';

class LlmClientResolver {
  final Dio dio;

  const LlmClientResolver({required this.dio});

  LlmClient resolve(LlmConfiguration configuration) {
    final baseUrl = configuration.baseUrl.trim();
    final uri = Uri.tryParse(baseUrl);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !{'http', 'https'}.contains(uri.scheme) ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw ArgumentError.value(
        configuration.baseUrl,
        'baseUrl',
        'Must be an absolute HTTP(S) URL without credentials or query data.',
      );
    }

    switch (configuration.provider) {
      case LlmProviderType.openaiCompatible:
      case LlmProviderType.openai:
      case LlmProviderType.lmStudio:
        if (configuration.provider == LlmProviderType.openai &&
            (configuration.apiKey == null ||
                configuration.apiKey!.trim().isEmpty)) {
          throw StateError('An API key is required for OpenAI.');
        }
        return OpenAiCompatibleClient(dio: dio, configuration: configuration);
    }
  }
}
