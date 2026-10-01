import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/routes.dart';

import '../bloc/chat_bloc.dart';
import '../bloc/chat_event.dart';
import '../bloc/chat_state.dart';

class ChatView extends StatefulWidget {
  const ChatView({super.key});

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<ChatView> {
  final TextEditingController _messageController = TextEditingController();

  void _sendMessage() {
    final content = _messageController.text.trim();

    if (content.isEmpty) {
      return;
    }

    final conversation = context.read<ChatBloc>().state.activeConversation;

    if (conversation == null) {
      return;
    }

    context.read<ChatBloc>().add(
      SendMessage(conversationId: conversation.id, content: content),
    );

    _messageController.clear();
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatBloc>().add(const LoadConversations());
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _createConversation() {
    context.read<ChatBloc>().add(const CreateConversation('New Conversation'));

    Navigator.of(context).pop();
  }

  void _selectConversation(String conversationId) {
    context.read<ChatBloc>().add(LoadConversation(conversationId));

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // =====================================================================
      // DRAWER
      // =====================================================================
      drawer: const _ConversationDrawer(),

      // =====================================================================
      // APP BAR
      // =====================================================================
      appBar: AppBar(
        leading: Builder(
          builder: (context) {
            return IconButton(
              tooltip: 'Open menu',
              icon: const Icon(Icons.menu_rounded),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        titleSpacing: 0,
        title: BlocBuilder<ChatBloc, ChatState>(
          buildWhen: (previous, current) =>
              previous.activeConversation != current.activeConversation,
          builder: (context, state) {
            return Text(
              state.activeConversation?.title ?? 'ImRabo',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            );
          },
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: () {
              context.read<ChatBloc>().add(const LoadConversations());
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),

      // =====================================================================
      // BODY
      // =====================================================================
      body: SafeArea(
        child: _ChatWorkspace(
          messageController: _messageController,
          onSend: _sendMessage,
        ),
      ),
    );
  }
}

// =============================================================================
// CONVERSATION DRAWER
// =============================================================================

class _ConversationDrawer extends StatelessWidget {
  const _ConversationDrawer();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 320,
      child: SafeArea(
        child: Column(
          children: [
            _DrawerHeader(
              onCreateConversation: () {
                context.read<ChatBloc>().add(
                  const CreateConversation('New Conversation'),
                );

                Navigator.of(context).pop();
              },
            ),

            const Divider(height: 1),

            const Expanded(child: _ConversationList()),

            const Divider(height: 1),

            const _AppNavigation(),
          ],
        ),
      ),
    );
  }
}

class _AppNavigation extends StatelessWidget {
  const _AppNavigation();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline_rounded),
            title: const Text('Chat'),
            selected: true,
            onTap: () {
              Navigator.of(context).pop();
            },
          ),

          ListTile(
            leading: const Icon(Icons.link_rounded),
            title: const Text('MCP servers'),
            onTap: () {
              Navigator.of(context).pop();

              Navigator.of(context).pushNamed(AppRoutes.mcpServers);
            },
          ),

          ListTile(
            leading: const Icon(Icons.build_outlined),
            title: const Text('Tools'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamed(AppRoutes.tools);
            },
          ),

          ListTile(
            leading: const Icon(Icons.psychology_outlined),
            title: const Text('Memory'),
            onTap: () {
              Navigator.of(context).pop();

              Navigator.of(context).pushNamed(AppRoutes.memory);
            },
          ),

          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () {
              Navigator.of(context).pop();

              Navigator.of(context).pushNamed(AppRoutes.settings);
            },
          ),
        ],
      ),
    );
  }
}
// =============================================================================
// DRAWER HEADER
// =============================================================================

class _DrawerHeader extends StatelessWidget {
  final VoidCallback onCreateConversation;

  const _DrawerHeader({required this.onCreateConversation});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 12, 16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'ImRabo',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () {
                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onCreateConversation,
              icon: const Icon(Icons.add_rounded, size: 19),
              label: const Text('New conversation'),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// CONVERSATION LIST
// =============================================================================

class _ConversationList extends StatelessWidget {
  const _ConversationList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        if (state.status == ChatStatus.loading && state.conversations.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.conversations.isEmpty) {
          return const _EmptyConversationList();
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          itemCount: state.conversations.length,
          itemBuilder: (context, index) {
            final conversation = state.conversations[index];

            final selected = state.activeConversation?.id == conversation.id;

            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: ListTile(
                selected: selected,
                selectedTileColor: Theme.of(
                  context,
                ).colorScheme.primaryContainer.withValues(alpha: 0.55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 2,
                ),
                leading: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 19,
                  color: selected
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                title: Text(
                  conversation.title.isEmpty
                      ? 'New conversation'
                      : conversation.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w600 : null,
                  ),
                ),
                subtitle: conversation.lastMessageAt != null
                    ? Text(_formatDate(conversation.lastMessageAt!))
                    : null,
                trailing: PopupMenuButton<String>(
                  tooltip: 'Conversation options',
                  onSelected: (value) {
                    if (value == 'delete') {
                      context.read<ChatBloc>().add(
                        DeleteConversation(conversation.id),
                      );
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded),
                          SizedBox(width: 10),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                  icon: const Icon(Icons.more_horiz_rounded, size: 20),
                ),
                onTap: () {
                  context.read<ChatBloc>().add(
                    LoadConversation(conversation.id),
                  );

                  Navigator.of(context).pop();
                },
              ),
            );
          },
        );
      },
    );
  }

  static String _formatDate(DateTime date) {
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}

// =============================================================================
// EMPTY CONVERSATIONS
// =============================================================================

class _EmptyConversationList extends StatelessWidget {
  const _EmptyConversationList();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.forum_outlined,
              size: 36,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 10),
            Text(
              'No conversations',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Create a conversation to get started.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// CHAT WORKSPACE
// =============================================================================

class _ChatWorkspace extends StatelessWidget {
  final TextEditingController messageController;
  final VoidCallback onSend;

  const _ChatWorkspace({required this.messageController, required this.onSend});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatBloc, ChatState>(
      builder: (context, state) {
        return Column(
          children: [
            Expanded(child: _MessageArea(state: state)),
            if (state.status == ChatStatus.sending)
              const LinearProgressIndicator(minHeight: 2),
            _MessageComposer(
              controller: messageController,
              onSend: onSend,
              enabled:
                  state.activeConversation != null &&
                  state.status != ChatStatus.sending,
            ),
          ],
        );
      },
    );
  }
}

// =============================================================================
// MESSAGE AREA
// =============================================================================

class _MessageArea extends StatelessWidget {
  final ChatState state;

  const _MessageArea({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.activeConversation == null) {
      return const _ChatEmptyState();
    }

    if (state.messages.isEmpty) {
      return const _ConversationEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      itemCount: state.messages.length,
      itemBuilder: (context, index) {
        final message = state.messages[index];

        final isUser = message.type.name.toLowerCase() == 'user';

        return _MessageBubble(content: message.content, isUser: isUser);
      },
    );
  }
}

// =============================================================================
// MESSAGE BUBBLE
// =============================================================================

class _MessageBubble extends StatelessWidget {
  final String content;
  final bool isUser;

  const _MessageBubble({required this.content, required this.isUser});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 760),
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isUser) ...[
              _Avatar(
                icon: Icons.auto_awesome_rounded,
                background: colors.primaryContainer,
                foreground: colors.onPrimaryContainer,
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isUser
                      ? colors.primaryContainer
                      : colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SelectableText(
                  content,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyLarge?.copyWith(height: 1.5),
                ),
              ),
            ),
            if (isUser) ...[
              const SizedBox(width: 10),
              _Avatar(
                icon: Icons.person_outline_rounded,
                background: colors.secondaryContainer,
                foreground: colors.onSecondaryContainer,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final IconData icon;
  final Color background;
  final Color foreground;

  const _Avatar({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Icon(icon, size: 17, color: foreground),
    );
  }
}

// =============================================================================
// EMPTY CHAT
// =============================================================================

class _ChatEmptyState extends StatelessWidget {
  const _ChatEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 32,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'How can I help?',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Open the menu to select or create a conversation.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationEmptyState extends StatelessWidget {
  const _ConversationEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.chat_outlined,
              size: 42,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Start the conversation',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            Text(
              'Send a message below to start chatting with ImRabo.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// MESSAGE COMPOSER
// =============================================================================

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
  Widget build(BuildContext context) {
    return SafeArea(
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
                    if (enabled) {
                      onSend();
                    }
                  },
                  decoration: InputDecoration(
                    hintText: enabled
                        ? 'Message ImRabo...'
                        : 'Select a conversation...',
                    filled: true,
                    fillColor: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.55),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                    enabledBorder: OutlineInputBorder(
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
}
