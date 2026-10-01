import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';

class LlmConfiguration {
  final LlmProviderType provider;
  final String baseUrl;
  final String model;
  final String? apiKey;

  const LlmConfiguration({
    required this.provider,
    required this.baseUrl,
    required this.model,
    this.apiKey,
  });
}
