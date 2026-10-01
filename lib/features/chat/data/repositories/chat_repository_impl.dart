import '../../domain/entities/chat_message.dart';
import '../../domain/entities/conversation.dart';
import '../../domain/entities/tool_execution.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_local_data_source.dart';
import '../models/chat_message_model.dart';
import '../models/conversation_model.dart';
import '../models/tool_execution_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final ChatLocalDataSource localDataSource;

  ChatRepositoryImpl({
    required this.localDataSource,
  });

  @override
  Future<List<Conversation>> getConversations() {
    return localDataSource.getConversations();
  }

  @override
  Future<Conversation?> getConversation(
    String conversationId,
  ) {
    return localDataSource.getConversation(
      conversationId,
    );
  }

  @override
  Future<List<ChatMessage>> getConversationMessages(
    String conversationId,
  ) {
    return localDataSource.getConversationMessages(
      conversationId,
    );
  }

  @override
  Future<Conversation> createConversation({
    required String title,
  }) {
    throw UnimplementedError(
      'Conversation creation requires an ID generation strategy.',
    );
  }

  @override
  Future<void> deleteConversation(
    String conversationId,
  ) {
    return localDataSource.deleteConversation(
      conversationId,
    );
  }

  @override
  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String content,
  }) {
    throw UnimplementedError(
      'Message execution belongs to the agent runtime.',
    );
  }

  @override
  Future<void> saveMessage(
    ChatMessage message,
  ) {
    return localDataSource.saveMessage(
      ChatMessageModel.fromEntity(message),
    );
  }

  @override
  Future<void> saveToolExecution(
    ToolExecution execution,
  ) {
    return localDataSource.saveToolExecution(
      ToolExecutionModel.fromEntity(execution),
    );
  }
}