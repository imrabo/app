import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/chat_repository.dart';
import 'chat_event.dart';
import 'chat_state.dart';

class ChatBloc extends Bloc<ChatEvent, ChatState> {
  final ChatRepository repository;

  ChatBloc({
    required this.repository,
  }) : super(const ChatState()) {
    on<LoadConversations>(_onLoadConversations);
    on<LoadConversation>(_onLoadConversation);
    on<CreateConversation>(_onCreateConversation);
    on<DeleteConversation>(_onDeleteConversation);
    on<SendMessage>(_onSendMessage);
    on<AddMessage>(_onAddMessage);
    on<ClearChatError>(_onClearError);
  }

  Future<void> _onLoadConversations(
    LoadConversations event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(
      status: ChatStatus.loading,
      clearError: true,
    ));

    try {
      final conversations = await repository.getConversations();

      emit(state.copyWith(
        status: ChatStatus.loaded,
        conversations: conversations,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadConversation(
    LoadConversation event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(
      status: ChatStatus.loading,
      clearError: true,
    ));

    try {
      final conversation = await repository.getConversation(
        event.conversationId,
      );

      if (conversation == null) {
        emit(state.copyWith(
          status: ChatStatus.failure,
          errorMessage: 'Conversation not found.',
        ));
        return;
      }

      final messages = await repository.getConversationMessages(
        event.conversationId,
      );

      emit(state.copyWith(
        status: ChatStatus.loaded,
        activeConversation: conversation,
        messages: messages,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onCreateConversation(
    CreateConversation event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(
      status: ChatStatus.creating,
      clearError: true,
    ));

    try {
      final conversation = await repository.createConversation(
        title: event.title,
      );

      emit(state.copyWith(
        status: ChatStatus.loaded,
        conversations: [
          conversation,
          ...state.conversations,
        ],
        activeConversation: conversation,
        messages: const [],
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onDeleteConversation(
    DeleteConversation event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(
      status: ChatStatus.deleting,
      clearError: true,
    ));

    try {
      await repository.deleteConversation(event.conversationId);

      final conversations = state.conversations
          .where((item) => item.id != event.conversationId)
          .toList();

      final isActive =
          state.activeConversation?.id == event.conversationId;

      emit(state.copyWith(
        status: ChatStatus.loaded,
        conversations: conversations,
        clearActiveConversation: isActive,
        messages: isActive ? const [] : state.messages,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onSendMessage(
    SendMessage event,
    Emitter<ChatState> emit,
  ) async {
    emit(state.copyWith(
      status: ChatStatus.sending,
      clearError: true,
    ));

    try {
      final message = await repository.sendMessage(
        conversationId: event.conversationId,
        content: event.content,
      );

      emit(state.copyWith(
        status: ChatStatus.loaded,
        messages: [
          ...state.messages,
          message,
        ],
      ));
    } catch (e) {
      emit(state.copyWith(
        status: ChatStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onAddMessage(
    AddMessage event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(
      messages: [
        ...state.messages,
        event.message,
      ],
    ));
  }

  void _onClearError(
    ClearChatError event,
    Emitter<ChatState> emit,
  ) {
    emit(state.copyWith(
      clearError: true,
    ));
  }
}