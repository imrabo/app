import '../entities/chat_message.dart';
import '../entities/tool_execution.dart';

abstract class ChatRepository {
  Future<List<ChatMessage>> getMessages(String conversationId);\n\n  Future<List<ToolExecution>> getToolExecutions(String conversationId);

  Future<ChatMessage> sendMessage({required ChatMessage message});

  Future<void> saveMessage(ChatMessage message);

  Future<void> saveToolExecution(ToolExecution execution);
}
