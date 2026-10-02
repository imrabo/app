import '../../domain/entities/conversation.dart';

class ConversationState {
  final bool isLoading;
  final String? error;
  final List<Conversation> conversations;
  final Conversation? selectedConversation;

  const ConversationState({
    this.isLoading = false,
    this.error,
    this.conversations = const [],
    this.selectedConversation,
  });

  ConversationState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
    List<Conversation>? conversations,
    Conversation? selectedConversation,
    bool clearSelection = false,
  }) => ConversationState(
    isLoading: isLoading ?? this.isLoading,
    error: clearError ? null : error ?? this.error,
    conversations: conversations ?? this.conversations,
    selectedConversation: clearSelection
        ? null
        : selectedConversation ?? this.selectedConversation,
  );
}
