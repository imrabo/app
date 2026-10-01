import '../../domain/entities/chat_message.dart';
import '../../domain/entities/conversation.dart';

enum ChatStatus {
  initial,
  loading,
  loaded,
  creating,
  sending,
  deleting,
  failure,
}

class ChatState {
  final ChatStatus status;
  final List<Conversation> conversations;
  final Conversation? activeConversation;
  final List<ChatMessage> messages;
  final String? errorMessage;

  const ChatState({
    this.status = ChatStatus.initial,
    this.conversations = const [],
    this.activeConversation,
    this.messages = const [],
    this.errorMessage,
  });

  ChatState copyWith({
    ChatStatus? status,
    List<Conversation>? conversations,
    Conversation? activeConversation,
    List<ChatMessage>? messages,
    String? errorMessage,
    bool clearActiveConversation = false,
    bool clearError = false,
  }) {
    return ChatState(
      status: status ?? this.status,
      conversations: conversations ?? this.conversations,
      activeConversation: clearActiveConversation
          ? null
          : activeConversation ?? this.activeConversation,
      messages: messages ?? this.messages,
      errorMessage: clearError
          ? null
          : errorMessage ?? this.errorMessage,
    );
  }
}