import '../../domain/entities/chat_message.dart';

sealed class ChatEvent {
  const ChatEvent();
}

final class LoadChatMessages extends ChatEvent {
  final String? conversationId;

  const LoadChatMessages(this.conversationId);
}

final class SendMessage extends ChatEvent {
  final ChatMessage message;

  const SendMessage(this.message);
}

final class AddMessage extends ChatEvent {
  final ChatMessage message;

  const AddMessage(this.message);
}

final class ClearChatError extends ChatEvent {
  const ClearChatError();
}
