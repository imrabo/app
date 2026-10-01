import '../../data/enums/chat_message_type_enum.dart';

class ChatMessage {
  final String id;
  final String conversationId;
  final String content;
  final ChatMessageType type;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.content,
    required this.type,
    required this.createdAt,
    this.updatedAt,
    this.metadata,
  });
}
