import 'dart:convert';

/// Global execution defaults for the main agent and imported specialist agents.
/// Stored locally so configuration does not depend on a remote service.
class AgentExecutionSettings {
  static const storageKey = 'agent_execution_settings_v1';

  final int mainMaxIterations;
  final int subAgentMaxIterations;
  final int mainTimeoutSeconds;
  final int subAgentTimeoutSeconds;
  final int maxToolCalls;
  final int retryAttempts;
  final bool detectRepeatedToolCalls;

  const AgentExecutionSettings({
    this.mainMaxIterations = 30,
    this.subAgentMaxIterations = 15,
    this.mainTimeoutSeconds = 300,
    this.subAgentTimeoutSeconds = 120,
    this.maxToolCalls = 100,
    this.retryAttempts = 1,
    this.detectRepeatedToolCalls = true,
  });

  factory AgentExecutionSettings.fromJson(Map<String, dynamic> json) =>
      AgentExecutionSettings(
        mainMaxIterations: _bounded(json['main_max_iterations'], 30, 1, 100),
        subAgentMaxIterations: _bounded(json['sub_agent_max_iterations'], 15, 1, 100),
        mainTimeoutSeconds: _bounded(json['main_timeout_seconds'], 300, 5, 1800),
        subAgentTimeoutSeconds: _bounded(json['sub_agent_timeout_seconds'], 120, 5, 1800),
        maxToolCalls: _bounded(json['max_tool_calls'], 100, 1, 500),
        retryAttempts: _bounded(json['retry_attempts'], 1, 0, 5),
        detectRepeatedToolCalls: json['detect_repeated_tool_calls'] as bool? ?? true,
      );

  static int _bounded(dynamic value, int fallback, int min, int max) =>
      value is int ? value.clamp(min, max) : fallback;

  Map<String, dynamic> toJson() => {
    'main_max_iterations': mainMaxIterations,
    'sub_agent_max_iterations': subAgentMaxIterations,
    'main_timeout_seconds': mainTimeoutSeconds,
    'sub_agent_timeout_seconds': subAgentTimeoutSeconds,
    'max_tool_calls': maxToolCalls,
    'retry_attempts': retryAttempts,
    'detect_repeated_tool_calls': detectRepeatedToolCalls,
  };

  String encode() => jsonEncode(toJson());

  factory AgentExecutionSettings.decode(String? raw) {
    if (raw == null || raw.isEmpty) return const AgentExecutionSettings();
    try {
      return AgentExecutionSettings.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      return const AgentExecutionSettings();
    }
  }

  AgentExecutionSettings copyWith({
    int? mainMaxIterations, int? subAgentMaxIterations,
    int? mainTimeoutSeconds, int? subAgentTimeoutSeconds,
    int? maxToolCalls, int? retryAttempts, bool? detectRepeatedToolCalls,
  }) => AgentExecutionSettings(
    mainMaxIterations: mainMaxIterations ?? this.mainMaxIterations,
    subAgentMaxIterations: subAgentMaxIterations ?? this.subAgentMaxIterations,
    mainTimeoutSeconds: mainTimeoutSeconds ?? this.mainTimeoutSeconds,
    subAgentTimeoutSeconds: subAgentTimeoutSeconds ?? this.subAgentTimeoutSeconds,
    maxToolCalls: maxToolCalls ?? this.maxToolCalls,
    retryAttempts: retryAttempts ?? this.retryAttempts,
    detectRepeatedToolCalls: detectRepeatedToolCalls ?? this.detectRepeatedToolCalls,
  );
}
