import '../../data/enums/llm_provider_type_enum.dart';
import '../../data/enums/theme_mode_enum.dart';

class Settings {
  final ThemeModeType themeMode;
  final LlmProviderType llmProvider;
  final String? llmBaseUrl;
  final String? llmModel;
  final bool enableMemory;
  final bool enableNotifications;
  final Map<String, dynamic>? metadata;

  const Settings({
    required this.themeMode,
    required this.llmProvider,
    this.llmBaseUrl,
    this.llmModel,
    this.enableMemory = true,
    this.enableNotifications = true,
    this.metadata,
  });
}