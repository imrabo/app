import '../../domain/entities/conversation.dart';

sealed class ConversationEvent {
  const ConversationEvent();
}

final class ConversationsStarted extends ConversationEvent {
  const ConversationsStarted();
}

final class ConversationsRefreshRequested extends ConversationEvent {
  const ConversationsRefreshRequested();
}

final class ConversationCreateRequested extends ConversationEvent {
  final String title;

  const ConversationCreateRequested(this.title);
}

final class ConversationUpdated extends ConversationEvent {
  final Conversation conversation;
  const ConversationUpdated(this.conversation);
}

final class ConversationDeleteRequested extends ConversationEvent {
  final String conversationId;

  const ConversationDeleteRequested(this.conversationId);
}

final class ConversationSelected extends ConversationEvent {
  final String? conversationId;

  const ConversationSelected(this.conversationId);
}

final class ConversationActivityUpdated extends ConversationEvent {
  final String conversationId;

  const ConversationActivityUpdated(this.conversationId);
}
