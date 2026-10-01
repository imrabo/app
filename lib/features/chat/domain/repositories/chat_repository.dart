import '../entities/chat_message.dart';
import '../entities/conversation.dart';
import '../entities/tool_execution.dart';

abstract class ChatRepository {
  Future<List<Conversation>> getConversations();

  Future<Conversation?> getConversation(
    String conversationId,
  );

  Future<List<ChatMessage>> getConversationMessages(
    String conversationId,
  );

  Future<Conversation> createConversation({
    required String title,
  });

  Future<void> deleteConversation(
    String conversationId,
  );

  Future<ChatMessage> sendMessage({
    required String conversationId,
    required String content,
  });

  Future<void> saveMessage(
    ChatMessage message,
  );

  Future<void> saveToolExecution(
    ToolExecution execution,
  );
}