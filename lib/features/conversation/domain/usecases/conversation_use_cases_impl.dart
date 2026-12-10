import '../entities/conversation.dart';
import '../repositories/conversation_repository.dart';
import 'conversation_use_cases.dart';

class ConversationUseCasesImpl implements ConversationUseCases {
  final ConversationRepository repository;

  ConversationUseCasesImpl({required this.repository});

  @override
  Future<List<Conversation>> getConversations() =>
      repository.getConversations();

  @override
  Future<Conversation?> getConversation(String id) =>
      repository.getConversation(id);

  @override
  Future<Conversation> createConversation({required String title}) =>
      repository.createConversation(title: title);

  @override
  Future<void> updateConversation(Conversation conversation) =>
      repository.updateConversation(conversation);

  @override
  Future<void> deleteConversation(String id) =>
      repository.deleteConversation(id);

  @override
  Future<void> updateLastMessageAt(String id, DateTime timestamp) =>
      repository.updateLastMessageAt(id, timestamp);
}
