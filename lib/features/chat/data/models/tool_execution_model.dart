import '../../domain/entities/tool_execution.dart';

class ToolExecutionModel {
  final String id;
  final String conversationId;
  final String messageId;
  final String toolName;
  final Map<String, dynamic> arguments;
  final dynamic result;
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
      id: json['id']?.toString() ?? '',
      conversationId: json['conversationId']?.toString() ?? '',
      messageId: json['messageId']?.toString() ?? '',
      toolName: json['toolName']?.toString() ?? '',
      arguments: _parseArguments(json['arguments']),
      result: json['result'],
      error: json['error']?.toString(),
      startedAt: _parseDateTime(json['startedAt']),
      completedAt: _parseNullableDateTime(json['completedAt']),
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

  ToolExecution toEntity() {
    return ToolExecution(
      id: id,
      conversationId: conversationId,
      messageId: messageId,
      toolName: toolName,
      arguments: arguments,
      result: result,
      error: error,
      startedAt: startedAt,
      completedAt: completedAt,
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

  static Map<String, dynamic> _parseArguments(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) return parsed;
    }

    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  static DateTime? _parseNullableDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;

    if (value is String) {
      return DateTime.tryParse(value);
    }

    return null;
  }
}
