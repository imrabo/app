import 'package:imrabo/core/agent/agent_loop.dart';
import 'package:imrabo/core/agent/agent_request.dart';
import 'package:imrabo/core/logging/logger.dart';
import 'package:imrabo/features/chat/data/enums/chat_message_type_enum.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/entities/tool_execution.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_local_data_source.dart';
import '../models/chat_message_model.dart';
import '../models/tool_execution_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatLocalDataSource localDataSource;
  final AgentLoop agentLoop;

  ChatRepositoryImpl({
    required this.localDataSource,
    required this.agentLoop,
  });

  @override
  Future<List<ChatMessage>> getMessages(String conversationId) =>
      localDataSource.getMessages(conversationId);

  @override
  Future<ChatMessage> sendMessage({required ChatMessage message}) async {
    final content = message.content.trim();
    if (content.isEmpty) {
      throw ArgumentError('Message content cannot be empty.');
    }
    try {
      final response = await agentLoop.run(
        AgentRequest(id: _generateId(), message: content),
      );
      final now = DateTime.now();
      return ChatMessageModel(
        id: _generateId(),
        conversationId: message.conversationId,
        content: response.content,
        type: ChatMessageType.assistant,
        createdAt: now,
        updatedAt: now,
        metadata: const {},
      );
    } catch (error, stackTrace) {
      logger.error(
        'Failed to generate assistant response',
        metadata: {
          'conversationId': message.conversationId,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );
      rethrow;
    }
  }

  @override
  Future<void> saveMessage(ChatMessage message) =>
      localDataSource.saveMessage(ChatMessageModel.fromEntity(message));

  @override
  Future<void> saveToolExecution(ToolExecution execution) =>
      localDataSource.saveToolExecution(
        ToolExecutionModel.fromEntity(execution),
      );

  String _generateId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${Object().hashCode}';
}
