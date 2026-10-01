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
  final DateTime updatedAt;

  Settings copyWith({
    ThemeModeType? themeMode,
    LlmProviderType? llmProvider,
    String? llmBaseUrl,
    bool clearLlmBaseUrl = false,
    String? llmModel,
    bool clearLlmModel = false,
    bool? enableMemory,
    bool? enableNotifications,
    Map<String, dynamic>? metadata,
    DateTime? updatedAt,
  }) {
    return Settings(
      themeMode: themeMode ?? this.themeMode,
      llmProvider: llmProvider ?? this.llmProvider,
      llmBaseUrl: clearLlmBaseUrl ? null : llmBaseUrl ?? this.llmBaseUrl,
      llmModel: clearLlmModel ? null : llmModel ?? this.llmModel,
      enableMemory: enableMemory ?? this.enableMemory,
      enableNotifications: enableNotifications ?? this.enableNotifications,
      metadata: metadata ?? this.metadata,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  const Settings({
    required this.themeMode,
    required this.llmProvider,
    this.llmBaseUrl,
    this.llmModel,
    this.enableMemory = true,
    this.enableNotifications = true,
    this.metadata,
    required this.updatedAt,
  });
}
