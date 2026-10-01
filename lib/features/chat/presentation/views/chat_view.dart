import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_state.dart';

class ChatView extends StatefulWidget {
  const ChatView({
    super.key,
  });

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _messageController =
      TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final content = _messageController.text.trim();

    if (content.isEmpty) {
      return;
    }

    final conversation =
        context.read<ChatBloc>().state.activeConversation;

    if (conversation == null) {
      return;
    }

    context.read<ChatBloc>().add(
          SendMessage(
            conversationId: conversation.id,
            content: content,
          ),
        );

    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        actions: [
          IconButton(
            onPressed: () {
              context.read<ChatBloc>().add(
                    const LoadConversations(),
                  );
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Row(
        children: [
          SizedBox(
            width: 280,
            child: _ConversationList(),
          ),
          const VerticalDivider(width: 1),
          Expanded(
            child: _ChatContent(
              messageController: _messageController,
              onSend: _sendMessage,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConversationList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        if (state.status == ChatStatus.loading &&
            state.conversations.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    context.read<ChatBloc>().add(
                          const CreateConversation(
                            'New Conversation',
                          ),
                        );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('New conversation'),
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: state.conversations.length,
                itemBuilder: (context, index) {
                  final conversation =
                      state.conversations[index];

                  final isSelected =
                      state.activeConversation?.id ==
                          conversation.id;

                  return ListTile(
                    selected: isSelected,
                    title: Text(
                      conversation.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: conversation.lastMessageAt != null
                        ? Text(
                            conversation.lastMessageAt
                                .toString(),
                          )
                        : null,
                    onTap: () {
                      context.read<ChatBloc>().add(
                            LoadConversation(
                              conversation.id,
                            ),
                          );
                    },
                    trailing: IconButton(
                      onPressed: () {
                        context.read<ChatBloc>().add(
                              DeleteConversation(
                                conversation.id,
                              ),
                            );
                      },
                      icon: const Icon(Icons.delete_outline),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ChatContent extends StatelessWidget {
  final TextEditingController messageController;
  final VoidCallback onSend;

  const _ChatContent({
    required this.messageController,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        if (state.activeConversation == null) {
          return const Center(
            child: Text(
              'Select a conversation or create a new one.',
            ),
          );
        }

        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: state.messages.length,
                itemBuilder: (context, index) {
                  final message = state.messages[index];

                  final isUser =
                      message.type.name == 'user';

                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      constraints: const BoxConstraints(
                        maxWidth: 700,
                      ),
                      margin:
                          const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: isUser
                            ? Theme.of(context)
                                .colorScheme
                                .primaryContainer
                            : Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                      child: Text(message.content),
                    ),
                  );
                },
              ),
            ),
            if (state.status == ChatStatus.sending)
              const LinearProgressIndicator(),
            _MessageInput(
              controller: messageController,
              onSend: onSend,
            ),
          ],
        );
      },
    );
  }
}

class _MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const _MessageInput({
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 5,
                onSubmitted: (_) => onSend(),
                decoration: const InputDecoration(
                  hintText: 'Message ImRabo...',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: onSend,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }
}