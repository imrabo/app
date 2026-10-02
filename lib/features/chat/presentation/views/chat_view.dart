import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/widgets/app_toaster.dart';
import 'package:imrabo/features/chat/data/enums/chat_message_type_enum.dart';
import 'package:imrabo/features/chat/domain/entities/chat_message.dart';
import 'package:imrabo/features/conversation/presentation/bloc/conversation_bloc.dart';
import 'package:imrabo/features/conversation/presentation/bloc/conversation_event.dart';
import 'package:imrabo/features/conversation/presentation/bloc/conversation_state.dart';
import 'package:imrabo/features/conversation/presentation/widgets/conversation_drawer.dart';

import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_state.dart';
import '../widgets/message_view.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ConversationBloc>().add(const ConversationsStarted());
      }
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final content = _messageController.text.trim();
    final conversationId = context
        .read<ConversationBloc>()
        .state
        .selectedConversation
        ?.id;
    if (content.isEmpty || conversationId == null) return;

    final now = DateTime.now();
    context.read<ChatBloc>().add(
      SendMessage(
        ChatMessage(
          id: '${now.microsecondsSinceEpoch}',
          conversationId: conversationId,
          content: content,
          type: ChatMessageType.user,
          createdAt: now,
          updatedAt: now,
          metadata: null,
        ),
      ),
    );
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<ConversationBloc, ConversationState>(
        listenWhen: (previous, current) =>
            previous.error != current.error && current.error != null,
        listener: (context, state) {
          // ScaffoldMessenger.of(context)
          //   ..hideCurrentSnackBar()
          //   ..showSnackBar(SnackBar(content: Text(state.error!)));

          AppToast.error(context, state.error!);
        },
      ),
      BlocListener<ConversationBloc, ConversationState>(
        listenWhen: (previous, current) =>
            previous.selectedConversation?.id !=
            current.selectedConversation?.id,
        listener: (context, state) {
          context.read<ChatBloc>().add(
            LoadChatMessages(state.selectedConversation?.id),
          );
        },
      ),
      BlocListener<ChatBloc, ChatState>(
        listenWhen: (previous, current) =>
            current is ChatLoaded &&
            current.didSendMessage &&
            (previous is! ChatLoaded || !previous.didSendMessage),
        listener: (context, state) {
          final id = state.conversationId;
          if (id != null) {
            context.read<ConversationBloc>().add(
              ConversationActivityUpdated(id),
            );
          }
        },
      ),
    ],
    child: Scaffold(
      drawer: const ConversationDrawer(),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            tooltip: 'Open menu',
            icon: const Icon(Icons.menu_rounded),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        titleSpacing: 0,
        centerTitle: true,
        title: BlocBuilder<ConversationBloc, ConversationState>(
          builder: (context, state) => Text(
            state.selectedConversation?.title ?? 'ImRabo',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              final id = context
                  .read<ConversationBloc>()
                  .state
                  .selectedConversation
                  ?.id;
              context.read<ConversationBloc>().add(
                const ConversationsRefreshRequested(),
              );
              context.read<ChatBloc>().add(LoadChatMessages(id));
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, thickness: 1),
        ),
      ),
      body: SafeArea(
        child: BlocBuilder<ChatBloc, ChatState>(
          builder: (context, state) {
            final selectedId = context
                .watch<ConversationBloc>()
                .state
                .selectedConversation
                ?.id;
            final isSending = state is ChatSending;
            return Column(
              children: [
                const Expanded(child: MessageView()),
                if (isSending) const LinearProgressIndicator(minHeight: 2),
                if (state is ChatFailure)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(
                      state.message,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                const Divider(height: 1),
                _MessageComposer(
                  controller: _messageController,
                  onSend: _sendMessage,
                  enabled: selectedId != null && !isSending,
                ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

class _MessageComposer extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool enabled;

  const _MessageComposer({
    required this.controller,
    required this.onSend,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 850),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                enabled: enabled,
                minLines: 1,
                maxLines: 6,
                textInputAction: TextInputAction.newline,
                onSubmitted: (_) {
                  if (enabled) onSend();
                },
                decoration: InputDecoration(
                  hintText: enabled
                      ? 'Message ImRabo...'
                      : 'Select a conversation...',
                  filled: true,
                  fillColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                      width: 1.2,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            IconButton.filled(
              tooltip: 'Send message',
              onPressed: enabled ? onSend : null,
              icon: const Icon(Icons.arrow_upward_rounded),
            ),
          ],
        ),
      ),
    ),
  );
}
