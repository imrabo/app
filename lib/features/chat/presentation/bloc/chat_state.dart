import '../../domain/entities/chat_message.dart';
import '../../domain/entities/tool_execution.dart';

class ChatData {
  final String? conversationId;
  final List<ChatMessage> messages;
  final List<ToolExecution> toolExecutions;

  const ChatData({
    this.conversationId,
    this.messages = const [],
    this.toolExecutions = const [],
  });

  ChatData copyWith({
    String? conversationId,
    List<ChatMessage>? messages,
    List<ToolExecution>? toolExecutions,
    bool clearConversation = false,
  }) => ChatData(
    conversationId: clearConversation
        ? null
        : conversationId ?? this.conversationId,
    messages: messages ?? this.messages,
    toolExecutions: toolExecutions ?? this.toolExecutions,
  );
}

sealed class ChatState {
  final ChatData data;

  const ChatState({this.data = const ChatData()});

  String? get conversationId => data.conversationId;
  List<ChatMessage> get messages => data.messages;
  List<ToolExecution> get toolExecutions => data.toolExecutions;
}

final class ChatInitial extends ChatState {
  const ChatInitial();
}

final class ChatLoading extends ChatState {
  const ChatLoading({super.data});
}

final class ChatLoaded extends ChatState {
  final bool didSendMessage;

  const ChatLoaded({super.data, this.didSendMessage = false});
}

final class ChatSending extends ChatState {
  const ChatSending({super.data});
}

final class ChatFailure extends ChatState {
  final String message;

  const ChatFailure({required this.message, super.data});
}
