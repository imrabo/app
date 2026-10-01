import '../../domain/entities/chat_message.dart';

sealed class ChatEvent {
  const ChatEvent();
}

final class LoadConversations extends ChatEvent {
  const LoadConversations();
}

final class LoadConversation extends ChatEvent {
  final String conversationId;

  const LoadConversation(this.conversationId);
}

final class CreateConversation extends ChatEvent {
  final String title;

  const CreateConversation(this.title);
}

final class DeleteConversation extends ChatEvent {
  final String conversationId;

  const DeleteConversation(this.conversationId);
}

final class SendMessage extends ChatEvent {
  final String conversationId;
  final String content;

  const SendMessage({
    required this.conversationId,
    required this.content,
  });
}

final class AddMessage extends ChatEvent {
  final ChatMessage message;

  const AddMessage(this.message);
}

final class ClearChatError extends ChatEvent {
  const ClearChatError();
}