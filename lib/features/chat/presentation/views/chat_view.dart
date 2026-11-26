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
  final FocusNode _messageFocusNode = FocusNode();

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
    _messageFocusNode.dispose();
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
    _messageFocusNode.requestFocus();
  }

  void _usePrompt(String prompt) {
    _messageController.text = prompt;
    _messageController.selection = TextSelection.collapsed(
      offset: prompt.length,
    );

    _messageFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return MultiBlocListener(
      listeners: [
        BlocListener<ConversationBloc, ConversationState>(
          listenWhen: (previous, current) =>
              previous.error != current.error && current.error != null,
          listener: (context, state) {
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
        backgroundColor: colorScheme.surface,

        drawer: const ConversationDrawer(),

        appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: colorScheme.surface,
          leading: Builder(
            builder: (context) => IconButton(
              tooltip: 'Open conversations',
              icon: const Icon(Icons.menu_rounded),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            ),
          ),
          titleSpacing: 0,
          title: BlocBuilder<ConversationBloc, ConversationState>(
            builder: (context, state) {
              final title = state.selectedConversation?.title ?? 'ImRabo';

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'AI workspace',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              );
            },
          ),
          actions: [
            IconButton(
              tooltip: 'Refresh conversation',
              onPressed: () {
                final id = context
                    .read<ConversationBloc>()
                    .state
                    .selectedConversation
                    ?.id;

                context.read<ConversationBloc>().add(
                  const ConversationsRefreshRequested(),
                );

                if (id != null) {
                  context.read<ChatBloc>().add(LoadChatMessages(id));
                }
              },
              icon: const Icon(Icons.refresh_rounded),
            ),
            const SizedBox(width: 8),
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
              final hasConversation = selectedId != null;

              return Column(
                children: [
                  // Conversation messages.
                  const Expanded(child: MessageView()),

                  // Sending indicator.
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: isSending
                        ? const LinearProgressIndicator(
                            key: ValueKey('sending'),
                            minHeight: 2,
                          )
                        : const SizedBox(key: ValueKey('idle'), height: 2),
                  ),

                  // Error presentation.
                  if (state is ChatFailure)
                    _ChatErrorBanner(message: state.message),

                  const Divider(height: 1),

                  // Message composer.
                  _MessageComposer(
                    controller: _messageController,
                    focusNode: _messageFocusNode,
                    onSend: _sendMessage,
                    onPromptSelected: _usePrompt,
                    enabled: hasConversation && !isSending,
                    isSending: isSending,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSend;
  final ValueChanged<String> onPromptSelected;
  final bool enabled;
  final bool isSending;

  const _MessageComposer({
    required this.controller,
    required this.focusNode,
    required this.onSend,
    required this.onPromptSelected,
    required this.enabled,
    required this.isSending,
  });

  static const List<String> _prompts = [
    'Explain something',
    'Help me write',
    'Summarize this',
    'Generate ideas',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quick prompts appear when the composer is empty.
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, child) {
                    if (value.text.trim().isNotEmpty || !enabled) {
                      return const SizedBox.shrink();
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _prompts.map((prompt) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                label: Text(prompt),
                                avatar: Icon(
                                  Icons.auto_awesome_rounded,
                                  size: 15,
                                  color: colorScheme.primary,
                                ),
                                backgroundColor: colorScheme
                                    .surfaceContainerHighest
                                    .withValues(alpha: 0.55),
                                side: BorderSide(
                                  color: colorScheme.outlineVariant.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                onPressed: () {
                                  onPromptSelected(switch (prompt) {
                                    'Explain something' =>
                                      'Explain this topic to me: ',
                                    'Help me write' => 'Help me write: ',
                                    'Summarize this' =>
                                      'Summarize the following: ',
                                    'Generate ideas' => 'Give me ideas for: ',
                                    _ => prompt,
                                  });
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    );
                  },
                ),

                // Main composer container.
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.55,
                    ),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: focusNode.hasFocus
                          ? colorScheme.primary.withValues(alpha: 0.65)
                          : colorScheme.outlineVariant.withValues(alpha: 0.5),
                      width: focusNode.hasFocus ? 1.4 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: controller,
                        focusNode: focusNode,
                        enabled: enabled,
                        minLines: 1,
                        maxLines: 6,
                        textInputAction: TextInputAction.newline,
                        keyboardType: TextInputType.multiline,
                        decoration: InputDecoration(
                          hintText: enabled
                              ? 'Message ImRabo...'
                              : isSending
                              ? 'ImRabo is thinking...'
                              : 'Select a conversation...',
                          hintStyle: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 2,
                          ),
                        ),
                        style: theme.textTheme.bodyLarge,
                      ),

                      const SizedBox(height: 6),

                      Row(
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.keyboard_return_rounded,
                                  size: 15,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Enter for a new line',
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Animated send button.
                          ValueListenableBuilder<TextEditingValue>(
                            valueListenable: controller,
                            builder: (context, value, child) {
                              final canSend =
                                  enabled && value.text.trim().isNotEmpty;

                              return AnimatedSwitcher(
                                duration: const Duration(milliseconds: 180),
                                transitionBuilder: (child, animation) {
                                  return ScaleTransition(
                                    scale: animation,
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  );
                                },
                                child: IconButton.filled(
                                  key: ValueKey(
                                    isSending
                                        ? 'loading'
                                        : canSend
                                        ? 'send'
                                        : 'disabled',
                                  ),
                                  tooltip: isSending
                                      ? 'Sending message'
                                      : 'Send message',
                                  onPressed: canSend ? onSend : null,
                                  style: IconButton.styleFrom(
                                    backgroundColor: colorScheme.primary,
                                    disabledBackgroundColor:
                                        colorScheme.surfaceContainerHighest,
                                    foregroundColor: colorScheme.onPrimary,
                                    disabledForegroundColor:
                                        colorScheme.onSurfaceVariant,
                                    minimumSize: const Size(44, 44),
                                    maximumSize: const Size(44, 44),
                                    padding: EdgeInsets.zero,
                                  ),
                                  icon: isSending
                                      ? const SizedBox(
                                          width: 19,
                                          height: 19,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Icon(
                                          canSend
                                              ? Icons.arrow_upward_rounded
                                              : Icons.arrow_upward_rounded,
                                          size: 21,
                                        ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                Center(
                  child: Text(
                    'ImRabo can make mistakes. Verify important information.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.75,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatErrorBanner extends StatelessWidget {
  final String message;

  const _ChatErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colorScheme.error.withValues(alpha: 0.2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: colorScheme.error,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
