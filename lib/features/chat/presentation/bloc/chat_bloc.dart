import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:imrabo/features/chat/domain/usecases/usecases.dart';

import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatUseCases chatUseCases;

  ChatBloc({required this.chatUseCases}) : super(const ChatInitial()) {
    on<LoadChatMessages>(_onLoadMessages);
    on<SendMessage>(_onSendMessage);
    on<AddMessage>(_onAddMessage);
    on<ClearChatError>(_onClearError);
  }

  Future<void> _onLoadMessages(
    LoadChatMessages event,
    Emitter<ChatState> emit,
  ) async {
    final id = event.conversationId;
    if (id == null) {
      emit(const ChatLoaded(data: ChatData()));
      return;
    }

    emit(ChatLoading(data: ChatData(conversationId: id)));
    try {
      final messages = await chatUseCases.getMessages(id);
      final executions = await chatUseCases.getToolExecutions(id);
      if (state.conversationId != id) return;
      emit(
        ChatLoaded(
          data: ChatData(
            conversationId: id,
            messages: messages,
            toolExecutions: executions,
          ),
        ),
      );
    } catch (error) {
      if (state.conversationId != id) return;
      emit(
        ChatFailure(
          message: error.toString(),
          data: ChatData(conversationId: id),
        ),
      );
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    final previous = state.data;
    if (previous.conversationId == null ||
        previous.conversationId != event.message.conversationId) {
      emit(
        ChatFailure(
          message: 'Select a conversation before sending a message.',
          data: previous,
        ),
      );
      return;
    }

    final userMessage = event.message;
    final visibleMessages = [...previous.messages, userMessage];
    final sendingData = previous.copyWith(messages: visibleMessages);
    emit(ChatSending(data: sendingData));

    try {
      await chatUseCases.saveMessage(userMessage);
      final assistantMessage = await chatUseCases.sendMessage(
        message: userMessage,
      );
      await chatUseCases.saveMessage(assistantMessage);
      final executions = await chatUseCases.getToolExecutions(
        event.message.conversationId,
      );
      if (state.conversationId != previous.conversationId) return;
      emit(
        ChatLoaded(
          data: previous.copyWith(
            messages: [...visibleMessages, assistantMessage],
            toolExecutions: executions,
          ),
          didSendMessage: true,
        ),
      );
    } catch (error) {
      if (state.conversationId != previous.conversationId) return;
      emit(
        ChatFailure(
          message: error.toString(),
          data: previous.copyWith(messages: visibleMessages),
        ),
      );
    }
  }

  void _onAddMessage(AddMessage event, Emitter<ChatState> emit) {
    emit(
      ChatLoaded(
        data: state.data.copyWith(messages: [...state.messages, event.message]),
      ),
    );
  }

  void _onClearError(ClearChatError event, Emitter<ChatState> emit) {
    emit(ChatLoaded(data: state.data));
  }
}
