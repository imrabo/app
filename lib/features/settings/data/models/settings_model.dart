import 'dart:convert';

import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';
import 'package:imrabo/features/settings/data/enums/theme_mode_enum.dart';
import 'package:imrabo/features/settings/domain/entities/settings.dart';

class SettingsModel {
  final ThemeModeType themeMode;
  final LlmProviderType llmProvider;
  final String? llmBaseUrl;
  final String? llmModel;
  final bool enableMemory;
  final bool enableNotifications;
  final Map<String, dynamic>? metadata;
  final DateTime updatedAt;

  const SettingsModel({
    required this.themeMode,
    required this.llmProvider,
    this.llmBaseUrl,
    this.llmModel,
    this.enableMemory = true,
    this.enableNotifications = true,
    this.metadata,
    required this.updatedAt,
  });

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    return SettingsModel(
      themeMode: ThemeModeType.values.byName(json['themeMode'] as String),
      llmProvider: LlmProviderType.values.byName(json['llmProvider'] as String),
      llmBaseUrl: json['llmBaseUrl'] as String?,
      llmModel: json['llmModel'] as String?,
      enableMemory: json['enableMemory'] as bool? ?? true,
      enableNotifications: json['enableNotifications'] as bool? ?? true,
      metadata: json['metadata'] != null
          ? Map<String, dynamic>.from(json['metadata'] as Map)
          : null,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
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
      updatedAt: entity.updatedAt,
    );
  }

  factory SettingsModel.fromDatabase(Map<String, dynamic> row) {
    return SettingsModel(
      themeMode: ThemeModeType.values.byName(row['theme_mode'] as String),
      llmProvider: LlmProviderType.values.byName(row['llm_provider'] as String),
      llmBaseUrl: row['llm_base_url'] as String?,
      llmModel: row['llm_model'] as String?,
      enableMemory: (row['enable_memory'] as int? ?? 1) == 1,
      enableNotifications: (row['enable_notifications'] as int? ?? 1) == 1,
      metadata: row['metadata'] != null
          ? Map<String, dynamic>.from(
              jsonDecode(row['metadata'] as String) as Map,
            )
          : null,
      updatedAt: DateTime.parse(row['updated_at'] as String),
    );
  }

  Settings toEntity() {
    return Settings(
      themeMode: themeMode,
      llmProvider: llmProvider,
      llmBaseUrl: llmBaseUrl,
      llmModel: llmModel,
      enableMemory: enableMemory,
      enableNotifications: enableNotifications,
      metadata: metadata,
      updatedAt: updatedAt,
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
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toDatabase() {
    return {
      'id': '1',
      'theme_mode': themeMode.name,
      'llm_provider': llmProvider.name,
      'llm_base_url': llmBaseUrl,
      'llm_model': llmModel,
      'enable_memory': enableMemory ? 1 : 0,
      'enable_notifications': enableNotifications ? 1 : 0,
      'metadata': metadata != null ? jsonEncode(metadata) : null,
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
