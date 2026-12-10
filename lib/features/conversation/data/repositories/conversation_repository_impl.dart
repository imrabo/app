import '../../domain/entities/conversation.dart';
import '../../domain/repositories/conversation_repository.dart';
import '../datasources/conversation_local_data_source.dart';
import '../models/conversation_model.dart';

class ConversationRepositoryImpl implements ConversationRepository {
  final ConversationLocalDataSource localDataSource;

  ConversationRepositoryImpl({required this.localDataSource});

  @override
  Future<List<Conversation>> getConversations() =>
      localDataSource.getConversations();

  @override
  Future<Conversation?> getConversation(String id) =>
      localDataSource.getConversation(id);

  @override
  Future<Conversation> createConversation({required String title}) async {
    final now = DateTime.now();
    final conversation = ConversationModel(
      id: '${now.microsecondsSinceEpoch}-${Object().hashCode}',
      title: title.trim().isEmpty ? 'New Conversation' : title.trim(),
      createdAt: now,
      updatedAt: now,
      metadata: const {},
    );
    await localDataSource.saveConversation(conversation);
    return conversation;
  }

  @override
  Future<void> updateConversation(Conversation conversation) =>
      localDataSource.updateConversation(
        ConversationModel(
          id: conversation.id,
          title: conversation.title,
          createdAt: conversation.createdAt,
          updatedAt: DateTime.now(),
          lastMessageAt: conversation.lastMessageAt,
          metadata: conversation.metadata,
        ),
      );

  @override
  Future<void> deleteConversation(String id) =>
      localDataSource.deleteConversation(id);

  @override
  Future<void> updateLastMessageAt(String id, DateTime timestamp) =>
      localDataSource.updateLastMessageAt(id, timestamp);
}
