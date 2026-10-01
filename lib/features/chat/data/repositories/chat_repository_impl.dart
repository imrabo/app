import 'package:imrabo/core/agent/agent_loop.dart';
import 'package:imrabo/core/agent/agent_request.dart';
import 'package:imrabo/core/logging/logger.dart';
import 'package:imrabo/features/chat/data/enums/chat_message_type_enum.dart';

import '../../domain/entities/chat_message.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/tool_execution.dart';
import '../../domain/repositories/chat_repository.dart';

import '../datasources/chat_local_data_source.dart';
import '../datasources/conversation_data_source.dart';

import '../models/chat_message_model.dart';
import '../models/conversation_model.dart';
import '../models/tool_execution_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatLocalDataSource localDataSource;
  final ConversationDataSource conversationDataSource;
  final AgentLoop agentLoop;

  ChatRepositoryImpl({
    required this.localDataSource,
    required this.conversationDataSource,
    required this.agentLoop,
  });

  @override
  Future<List<Conversation>> getConversations() async {
    logger.debug('Repository: loading conversations');

    try {
      final conversations = await conversationDataSource.getConversations();

      logger.info(
        'Repository: conversations loaded',
        metadata: {'count': conversations.length},
      );

      return conversations;
    } catch (error) {
      logger.error(
        'Repository: failed to load conversations',
        metadata: {'error': error.toString()},
      );

      rethrow;
    }
  }

  @override
  Future<Conversation?> getConversation(String conversationId) async {
    logger.debug(
      'Repository: loading conversation',
      metadata: {'conversationId': conversationId},
    );

    try {
      final conversation = await conversationDataSource.getConversation(
        conversationId,
      );

      if (conversation == null) {
        logger.warning(
          'Repository: conversation not found',
          metadata: {'conversationId': conversationId},
        );
      } else {
        logger.info(
          'Repository: conversation loaded',
          metadata: {'conversationId': conversationId},
        );
      }

      return conversation;
    } catch (error) {
      logger.error(
        'Repository: failed to load conversation',
        metadata: {'conversationId': conversationId, 'error': error.toString()},
      );

      rethrow;
    }
  }

  @override
  Future<List<ChatMessage>> getConversationMessages(
    String conversationId,
  ) async {
    logger.debug(
      'Repository: loading conversation messages',
      metadata: {'conversationId': conversationId},
    );

    try {
      final messages = await localDataSource.getConversationMessages(
        conversationId,
      );

      logger.info(
        'Repository: conversation messages loaded',
        metadata: {'conversationId': conversationId, 'count': messages.length},
      );

      return messages;
    } catch (error) {
      logger.error(
        'Repository: failed to load conversation messages',
        metadata: {'conversationId': conversationId, 'error': error.toString()},
      );

      rethrow;
    }
  }

  @override
  Future<Conversation> createConversation({required String title}) async {
    logger.debug(
      'Repository: creating conversation',
      metadata: {'title': title},
    );

    try {
      final now = DateTime.now();

      final conversation = ConversationModel(
        id: _generateId(),
        title: title.trim().isEmpty ? 'New Conversation' : title.trim(),
        createdAt: now,
        updatedAt: now,
        lastMessageAt: null,
        metadata: const {},
      );

      await conversationDataSource.saveConversation(conversation);

      logger.info(
        'Repository: conversation created',
        metadata: {
          'conversationId': conversation.id,
          'title': conversation.title,
        },
      );

      return conversation;
    } catch (error) {
      logger.error(
        'Repository: failed to create conversation',
        metadata: {'title': title, 'error': error.toString()},
      );

      rethrow;
    }
  }

  @override
  Future<void> deleteConversation(String conversationId) async {
    logger.debug(
      'Repository: deleting conversation',
      metadata: {'conversationId': conversationId},
    );

    try {
      await conversationDataSource.deleteConversation(conversationId);

      logger.info(
        'Repository: conversation deleted',
        metadata: {'conversationId': conversationId},
      );
    } catch (error) {
      logger.error(
        'Repository: failed to delete conversation',
        metadata: {'conversationId': conversationId, 'error': error.toString()},
      );

      rethrow;
    }
  }

  @override
  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String content,
  }) async {
    final messageContent = content.trim();

    logger.debug(
      'Repository: sending message',
      metadata: {
        'conversationId': conversationId,
        'contentLength': messageContent.length,
      },
    );

    if (messageContent.isEmpty) {
      logger.warning(
        'Repository: empty message rejected',
        metadata: {'conversationId': conversationId},
      );

      throw ArgumentError('Message content cannot be empty.');
    }

    try {
      final conversation = await conversationDataSource.getConversation(
        conversationId,
      );

      if (conversation == null) {
        logger.error(
          'Repository: conversation not found',
          metadata: {'conversationId': conversationId},
        );

        throw StateError('Conversation not found: $conversationId');
      }

      /*
       * Save the user's message first.
       */
      final userMessage = ChatMessageModel(
        id: _generateId(),
        conversationId: conversationId,
        content: messageContent,
        type: ChatMessageType.user,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        metadata: const {},
      );

      await localDataSource.saveMessage(userMessage);

      logger.info(
        'Repository: user message saved',
        metadata: {
          'messageId': userMessage.id,
          'conversationId': conversationId,
        },
      );

      /*
       * Update conversation activity.
       */
      final updatedConversation = ConversationModel(
        id: conversation.id,
        title: conversation.title,
        createdAt: conversation.createdAt,
        updatedAt: DateTime.now(),
        lastMessageAt: DateTime.now(),
        metadata: conversation.metadata,
      );

      await conversationDataSource.saveConversation(updatedConversation);

      /*
       * Run the agent.
       */
      logger.debug(
        'Repository: running agent',
        metadata: {'conversationId': conversationId},
      );

      final response = await agentLoop.run(
        AgentRequest(id: _generateId(), message: messageContent),
      );

      logger.info(
        'Repository: agent response received',
        metadata: {
          'conversationId': conversationId,
          'requestId': response.requestId,
          'contentLength': response.content.length,
        },
      );

      /*
       * Save assistant response.
       */
      final assistantMessage = ChatMessageModel(
        id: _generateId(),
        conversationId: conversationId,
        content: response.content,
        type: ChatMessageType.assistant,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        metadata: const {},
      );

      await localDataSource.saveMessage(assistantMessage);

      /*
       * Update conversation again.
       */
      final finalConversation = ConversationModel(
        id: conversation.id,
        title: conversation.title,
        createdAt: conversation.createdAt,
        updatedAt: DateTime.now(),
        lastMessageAt: DateTime.now(),
        metadata: conversation.metadata,
      );

      await conversationDataSource.saveConversation(finalConversation);

      logger.info(
        'Repository: assistant message saved',
        metadata: {
          'messageId': assistantMessage.id,
          'conversationId': conversationId,
        },
      );

      return assistantMessage;
    } catch (error) {
      logger.error(
        'Repository: failed to send message',
        metadata: {'conversationId': conversationId, 'error': error.toString()},
      );

      rethrow;
    }
  }

  @override
  Future<void> saveMessage(ChatMessage message) async {
    logger.debug(
      'Repository: saving message',
      metadata: {
        'messageId': message.id,
        'conversationId': message.conversationId,
      },
    );

    try {
      await localDataSource.saveMessage(ChatMessageModel.fromEntity(message));

      logger.info(
        'Repository: message saved',
        metadata: {
          'messageId': message.id,
          'conversationId': message.conversationId,
        },
      );
    } catch (error) {
      logger.error(
        'Repository: failed to save message',
        metadata: {
          'messageId': message.id,
          'conversationId': message.conversationId,
          'error': error.toString(),
        },
      );

      rethrow;
    }
  }

  @override
  Future<void> saveToolExecution(ToolExecution execution) async {
    logger.debug(
      'Repository: saving tool execution',
      metadata: {
        'executionId': execution.id,
        'conversationId': execution.conversationId,
      },
    );

    try {
      await localDataSource.saveToolExecution(
        ToolExecutionModel.fromEntity(execution),
      );

      logger.info(
        'Repository: tool execution saved',
        metadata: {
          'executionId': execution.id,
          'conversationId': execution.conversationId,
        },
      );
    } catch (error) {
      logger.error(
        'Repository: failed to save tool execution',
        metadata: {
          'executionId': execution.id,
          'conversationId': execution.conversationId,
          'error': error.toString(),
        },
      );

      rethrow;
    }
  }

  String _generateId() {
    return '${DateTime.now().microsecondsSinceEpoch}-'
        '${Object().hashCode}';
  }
}
