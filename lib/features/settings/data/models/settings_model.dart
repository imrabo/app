import '../../domain/entities/settings.dart';
import '../enums/llm_provider_type_enum.dart';
import '../enums/theme_mode_enum.dart';

class SettingsModel extends Settings {
  const SettingsModel({
    required super.themeMode,
    required super.llmProvider,
    super.llmBaseUrl,
    super.llmModel,
    super.enableMemory,
    super.enableNotifications,
    super.metadata,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      themeMode: ThemeModeType.values.byName(
        json['themeMode'] as String,
      ),
      llmProvider: LlmProviderType.values.byName(
        json['llmProvider'] as String,
      ),
      llmBaseUrl: json['llmBaseUrl'] as String?,
      llmModel: json['llmModel'] as String?,
      enableMemory: json['enableMemory'] as bool? ?? true,
      enableNotifications:
          json['enableNotifications'] as bool? ?? true,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : null,
    );
  }

  factory SettingsModel.fromEntity(Settings entity) {
    return SettingsModel(
      themeMode: entity.themeMode,
      llmProvider: entity.llmProvider,
      llmBaseUrl: entity.llmBaseUrl,
      llmModel: entity.llmModel,
      enableMemory: entity.enableMemory,
      enableNotifications: entity.enableNotifications,
      metadata: entity.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'llmProvider': llmProvider.name,
      'llmBaseUrl': llmBaseUrl,
      'llmModel': llmModel,
      'enableMemory': enableMemory,
      'enableNotifications': enableNotifications,
      'metadata': metadata,
    };
  }
}