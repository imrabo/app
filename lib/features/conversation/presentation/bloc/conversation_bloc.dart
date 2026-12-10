import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/conversation.dart';
import '../../domain/usecases/conversation_use_cases.dart';
import 'conversation_event.dart';
import 'conversation_state.dart';

class ConversationBloc extends Bloc<ConversationEvent, ConversationState> {
  final ConversationUseCases useCases;

  ConversationBloc({required this.useCases})
    : super(const ConversationState()) {
    on<ConversationsStarted>(_onRefresh);
    on<ConversationsRefreshRequested>(_onRefresh);
    on<ConversationCreateRequested>(_onCreate);
    on<ConversationUpdated>(_onUpdate);
    on<ConversationDeleteRequested>(_onDelete);
    on<ConversationSelected>(_onSelect);
    on<ConversationActivityUpdated>(_onActivityUpdated);
  }

  Future<void> _onRefresh(
    ConversationEvent event,
    Emitter<ConversationState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final conversations = await useCases.getConversations();
      Conversation? selected;
      final selectedId = state.selectedConversation?.id;
      if (selectedId != null) {
        for (final conversation in conversations) {
          if (conversation.id == selectedId) {
            selected = conversation;
            break;
          }
        }
      }
      emit(
        state.copyWith(
          isLoading: false,
          conversations: conversations,
          selectedConversation: selected,
          clearSelection:
              state.selectedConversation != null && selected == null,
        ),
      );
    } catch (error) {
      emit(state.copyWith(isLoading: false, error: error.toString()));
    }
  }

  Future<void> _onCreate(
    ConversationCreateRequested event,
    Emitter<ConversationState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final conversation = await useCases.createConversation(
        title: event.title,
      );
      emit(
        state.copyWith(
          isLoading: false,
          conversations: [conversation, ...state.conversations],
          selectedConversation: conversation,
        ),
      );
    } catch (error) {
      emit(state.copyWith(isLoading: false, error: error.toString()));
    }
  }

  Future<void> _onUpdate(
    ConversationUpdated event,
    Emitter<ConversationState> emit,
  ) async {
    try {
      await useCases.updateConversation(event.conversation);
      final conversations = state.conversations
          .map((item) => item.id == event.conversation.id ? event.conversation : item)
          .toList();
      emit(
        state.copyWith(
          conversations: conversations,
          selectedConversation:
              state.selectedConversation?.id == event.conversation.id
                  ? event.conversation
                  : state.selectedConversation,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(state.copyWith(error: error.toString()));
    }
  }

  Future<void> _onDelete(
    ConversationDeleteRequested event,
    Emitter<ConversationState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await useCases.deleteConversation(event.conversationId);
      final conversations = state.conversations
          .where((item) => item.id != event.conversationId)
          .toList();
      emit(
        state.copyWith(
          isLoading: false,
          conversations: conversations,
          clearSelection:
              state.selectedConversation?.id == event.conversationId,
        ),
      );
    } catch (error) {
      emit(state.copyWith(isLoading: false, error: error.toString()));
    }
  }

  Future<void> _onSelect(
    ConversationSelected event,
    Emitter<ConversationState> emit,
  ) async {
    if (event.conversationId == null) {
      emit(state.copyWith(clearSelection: true));
      return;
    }
    try {
      final conversation = await useCases.getConversation(
        event.conversationId!,
      );
      if (conversation == null) {
        emit(state.copyWith(error: 'Conversation not found.'));
        return;
      }
      final metadata = <String, dynamic>{
        ...?conversation.metadata,
        'unread': false,
      };
      final readConversation = Conversation(
        id: conversation.id,
        title: conversation.title,
        createdAt: conversation.createdAt,
        updatedAt: conversation.updatedAt,
        lastMessageAt: conversation.lastMessageAt,
        metadata: metadata,
      );
      await useCases.updateConversation(readConversation);
      final conversations = state.conversations
          .map((item) => item.id == readConversation.id ? readConversation : item)
          .toList();
      emit(
        state.copyWith(
          conversations: conversations,
          selectedConversation: readConversation,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(state.copyWith(error: error.toString()));
    }
  }

  Future<void> _onActivityUpdated(
    ConversationActivityUpdated event,
    Emitter<ConversationState> emit,
  ) async {
    try {
      final timestamp = DateTime.now();
      await useCases.updateLastMessageAt(event.conversationId, timestamp);
      final current = state.selectedConversation;
      final selected = current?.id == event.conversationId
          ? await useCases.getConversation(event.conversationId)
          : current;
      final conversations = await useCases.getConversations();
      emit(
        state.copyWith(
          conversations: conversations,
          selectedConversation: selected,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(state.copyWith(error: error.toString()));
    }
  }
}
