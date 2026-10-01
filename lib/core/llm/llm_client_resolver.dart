import 'package:dio/dio.dart';
import 'package:imrabo/core/llm/providers/openai_compatible_client.dart';
import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';

import 'llm_client.dart';
import 'llm_configuration.dart';

class LlmClientResolver {
  final Dio dio;

  const LlmClientResolver({required this.dio});

  LlmClient resolve(LlmConfiguration configuration) {
    switch (configuration.provider) {
      case LlmProviderType.openaiCompatible:
        return OpenAiCompatibleClient(dio: dio, configuration: configuration);
      case LlmProviderType.openai:
        // TODO: Handle this case.
        throw UnimplementedError();
      case LlmProviderType.lmStudio:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }
}
