// ignore_for_file: avoid_dynamic_calls

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/features/activity/presentation/activity_screen.dart';
import 'package:imrabo/routes.dart';

import '../../domain/entities/conversation.dart';
import '../bloc/conversation_bloc.dart';
import '../bloc/conversation_event.dart';
import '../bloc/conversation_state.dart';

class ConversationDrawer extends StatefulWidget {
  const ConversationDrawer({super.key});

  @override
  State<ConversationDrawer> createState() => _ConversationDrawerState();
}

class _ConversationDrawerState extends State<ConversationDrawer> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _createConversation() {
    context.read<ConversationBloc>().add(
      const ConversationCreateRequested('New Conversation'),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Drawer(
      width: 340,
      backgroundColor: colorScheme.surface,
      elevation: 1,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Workspace header.
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 14, 16),
              child: Row(
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      color: colorScheme.onPrimaryContainer,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ImRabo',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        Text(
                          'AI workspace',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close sidebar',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),

            // New conversation button.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: FilledButton.icon(
                  onPressed: _createConversation,
                  icon: const Icon(Icons.add_rounded, size: 20),
                  label: const Text(
                    'New chat',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Search conversations.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.trim().toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search conversations',
                  hintStyle: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        )
                      : null,
                  filled: true,
                  fillColor: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: colorScheme.primary.withValues(alpha: 0.6),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            const Divider(height: 1),

            // Conversation list.
            Expanded(child: _ConversationList(searchQuery: _searchQuery)),

            const Divider(height: 1),

            // Bottom navigation.
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  _DrawerNavigationTile(
                    icon: Icons.groups_2_outlined,
                    title: 'Assistants',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushNamed(AppRoutes.subAgents);
                    },
                  ),
                  const SizedBox(height: 4),
                  _DrawerNavigationTile(
                    icon: Icons.explore_outlined,
                    title: 'Discover assistants',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushNamed(AppRoutes.subAgentMarketplace);
                    },
                  ),
                  const SizedBox(height: 4),
                  _DrawerNavigationTile(
                    icon: Icons.timeline_rounded,
                    title: 'Activity',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ActivityScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 4),
                  _DrawerNavigationTile(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushNamed(AppRoutes.settings);
                    },
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: colorScheme.tertiary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'ImRabo workspace',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),

                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversationList extends StatelessWidget {
  final String searchQuery;

  const _ConversationList({required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return BlocBuilder<ConversationBloc, ConversationState>(
      builder: (context, state) {
        if (state.isLoading && state.conversations.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final filtered = state.conversations.where((conversation) {
          final assistantName = conversation.metadata?['assistantName'];
          return conversation.title.toLowerCase().contains(searchQuery) ||
              (assistantName is String &&
                  assistantName.toLowerCase().contains(searchQuery));
        }).toList()
          ..sort((a, b) {
            final aDate = a.lastMessageAt ?? a.updatedAt ?? a.createdAt;
            final bDate = b.lastMessageAt ?? b.updatedAt ?? b.createdAt;
            return bDate.compareTo(aDate);
          });

        if (filtered.isEmpty) {
          final searching = searchQuery.isNotEmpty;
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    searching ? Icons.search_off_rounded : Icons.forum_outlined,
                    size: 36,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    searching ? 'No conversations found' : 'Your inbox is empty',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    searching
                        ? 'Try a different title or assistant name.'
                        : 'Start a new chat to see it here.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final now = DateTime.now();
        final today = <Conversation>[];
        final yesterday = <Conversation>[];
        final thisWeek = <Conversation>[];
        final older = <Conversation>[];

        for (final conversation in filtered) {
          final date = conversation.lastMessageAt ??
              conversation.updatedAt ??
              conversation.createdAt;
          final day = DateTime(date.year, date.month, date.day);
          final todayStart = DateTime(now.year, now.month, now.day);
          final daysAgo = todayStart.difference(day).inDays;
          if (daysAgo <= 0) {
            today.add(conversation);
          } else if (daysAgo == 1) {
            yesterday.add(conversation);
          } else if (daysAgo < 7) {
            thisWeek.add(conversation);
          } else {
            older.add(conversation);
          }
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 16),
          children: [
            if (today.isNotEmpty) ...[
              const _SectionLabel(title: 'TODAY'),
              const SizedBox(height: 7),
              ...today.map((item) => _ConversationTile(
                    conversation: item,
                    selected: state.selectedConversation?.id == item.id,
                  )),
            ],
            if (yesterday.isNotEmpty) ...[
              const SizedBox(height: 18),
              const _SectionLabel(title: 'YESTERDAY'),
              const SizedBox(height: 7),
              ...yesterday.map((item) => _ConversationTile(
                    conversation: item,
                    selected: state.selectedConversation?.id == item.id,
                  )),
            ],
            if (thisWeek.isNotEmpty) ...[
              const SizedBox(height: 18),
              const _SectionLabel(title: 'PREVIOUS 7 DAYS'),
              const SizedBox(height: 7),
              ...thisWeek.map((item) => _ConversationTile(
                    conversation: item,
                    selected: state.selectedConversation?.id == item.id,
                  )),
            ],
            if (older.isNotEmpty) ...[
              const SizedBox(height: 18),
              const _SectionLabel(title: 'OLDER'),
              const SizedBox(height: 7),
              ...older.map((item) => _ConversationTile(
                    conversation: item,
                    selected: state.selectedConversation?.id == item.id,
                  )),
            ],
          ],
        );
      },
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final Conversation conversation;
  final bool selected;

  const _ConversationTile({required this.conversation, required this.selected});

  Future<void> _deleteConversation(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded),
          title: const Text('Delete conversation?'),
          content: const Text(
            'This conversation will be deleted. This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      context.read<ConversationBloc>().add(
        ConversationDeleteRequested(conversation.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final title = conversation.title.isEmpty
        ? 'New conversation'
        : conversation.title;
    final assistantName = conversation.metadata?['assistantName'];
    final preview = conversation.metadata?['lastMessagePreview'] ??
        conversation.metadata?['preview'];
    final timestamp = conversation.lastMessageAt ??
        conversation.updatedAt ??
        conversation.createdAt;

    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: selected
            ? colorScheme.secondaryContainer.withValues(alpha: 0.72)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () {
            context.read<ConversationBloc>().add(
              ConversationSelected(conversation.id),
            );

            Navigator.of(context).pop();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: selected
                        ? colorScheme.primary.withValues(alpha: 0.12)
                        : colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 18,
                    color: selected
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        preview is String && preview.trim().isNotEmpty
                            ? preview
                            : assistantName is String && assistantName.isNotEmpty
                                ? 'With $assistantName'
                                : 'Conversation',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _formatDate(timestamp),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Conversation options',
                  onSelected: (value) {
                    if (value == 'delete') {
                      _deleteConversation(context);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 19),
                          SizedBox(width: 10),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                  icon: Icon(
                    Icons.more_horiz_rounded,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 38,
                    minHeight: 38,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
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

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _DrawerNavigationTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _DrawerNavigationTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      dense: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Icon(icon, size: 21, color: colorScheme.onSurfaceVariant),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 19),
      onTap: onTap,
    );
  }
}
