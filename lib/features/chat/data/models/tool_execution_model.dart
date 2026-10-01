import '../../domain/entities/tool_execution.dart';

class ToolExecutionModel {
  final String id;
  final String conversationId;
  final String messageId;
  final String toolName;
  final Map<String, dynamic> arguments;
  final String result;
  final String? error;
  final DateTime startedAt;
  final DateTime? completedAt;

  ToolExecutionModel({
    required this.id,
    required this.conversationId,
    required this.messageId,
    required this.toolName,
    required this.arguments,
    required this.result,
    required this.error,
    required this.startedAt,
    required this.completedAt,
  });

  factory ToolExecutionModel.fromJson(Map<String, dynamic> json) {
    return ToolExecutionModel(
      id: json['id'] as String,
      conversationId: json['conversationId'] as String,
      messageId: json['messageId'] as String,
      toolName: json['toolName'] as String,
      arguments: Map<String, dynamic>.from(json['arguments'] as Map),
      result: json['result'],
      error: json['error'] as String?,
      startedAt: DateTime.parse(json['startedAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }

  factory ToolExecutionModel.fromEntity(ToolExecution entity) {
    return ToolExecutionModel(
      id: entity.id,
      conversationId: entity.conversationId,
      messageId: entity.messageId,
      toolName: entity.toolName,
      arguments: entity.arguments,
      result: entity.result,
      error: entity.error,
      startedAt: entity.startedAt,
      completedAt: entity.completedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversationId': conversationId,
      'messageId': messageId,
      'toolName': toolName,
      'arguments': arguments,
      'result': result,
      'error': error,
      'startedAt': startedAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }
}
