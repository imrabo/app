import 'package:imrabo/core/agent/agent_loop.dart';
import 'package:imrabo/core/agent/agent_request.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/logging/logger.dart';
import 'package:imrabo/core/services/activity/activity_local_data_source.dart';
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

  ChatRepositoryImpl({required this.localDataSource, required this.agentLoop});

  @override
  Future<List<ChatMessage>> getMessages(String conversationId) =>
      localDataSource.getMessages(conversationId);

  @override
  Future<List<ToolExecution>> getToolExecutions(String conversationId) async =>
      (await localDataSource.getToolExecutions(
        conversationId,
      )).map((execution) => execution.toEntity()).toList();

  @override
  Future<ChatMessage> sendMessage({required ChatMessage message}) async {
    final content = message.content.trim();
    final attachments = message.metadata?['attachments'];
    final hasAttachments = attachments is List && attachments.isNotEmpty;
    if (content.isEmpty && !hasAttachments) {
      throw ArgumentError('Add a message or at least one attachment.');
    }
    final requestId = _generateId();
    await locator<ActivityLocalDataSource>().record(
      conversationId: message.conversationId,
      requestId: requestId,
      type: 'chat',
      title: 'User message sent',
      status: 'success',
      details: {
        'messageId': message.id,
        'contentLength': content.length,
        'attachments': hasAttachments,
      },
    );
    try {
      final response = await agentLoop.run(
        AgentRequest(
          id: requestId,
          message: content,
          conversationId: message.conversationId,
          metadata: message.metadata ?? const {},
        ),
      );
      final now = DateTime.now();
      await locator<ActivityLocalDataSource>().record(
        conversationId: message.conversationId,
        requestId: requestId,
        type: 'chat',
        title: 'Assistant response generated',
        status: 'success',
        details: {
          'responseLength': response.content.length,
          'agent': response.metadata,
          'toolCount': response.executions.length,
        },
      );
      final assistantMessage = ChatMessageModel(
        id: _generateId(),
        conversationId: message.conversationId,
        content: response.content,
        type: ChatMessageType.assistant,
        createdAt: now,
        updatedAt: now,
        metadata: const {},
      );
      // tool_executions.message_id references chat_messages, so persist
      // the assistant row before inserting its execution records.
      await saveMessage(assistantMessage);
      for (var index = 0; index < response.executions.length; index++) {
        final execution = response.executions[index];
        await saveToolExecution(
          ToolExecution(
            id: '${message.id}-${index + 1}',
            conversationId: message.conversationId,
            messageId: assistantMessage.id,
            toolName: execution.capabilityId,
            arguments: execution.arguments,
            result: execution.result,
            error: execution.error,
            startedAt: execution.startedAt,
            completedAt: execution.completedAt,
          ),
        );
      }
      return assistantMessage;
    } catch (error, stackTrace) {
      await locator<ActivityLocalDataSource>().record(
        conversationId: message.conversationId,
        requestId: requestId,
        type: 'error',
        title: 'Assistant response failed',
        status: 'error',
        details: {'error': error.toString()},
      );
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
  Future<void> saveToolExecution(ToolExecution execution) => localDataSource
      .saveToolExecution(ToolExecutionModel.fromEntity(execution));

  String _generateId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${Object().hashCode}';
}
