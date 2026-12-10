import '../entities/conversation.dart';

abstract interface class ConversationUseCases {
  Future<List<Conversation>> getConversations();
  Future<Conversation?> getConversation(String id);
  Future<Conversation> createConversation({required String title});
  Future<void> updateConversation(Conversation conversation);\n  Future<void> deleteConversation(String id);
  Future<void> updateLastMessageAt(String id, DateTime timestamp);
}
