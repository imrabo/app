import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:imrabo/features/chat/data/enums/chat_message_type_enum.dart';
import 'package:url_launcher/url_launcher.dart';

import '../bloc/chat_bloc.dart';
import '../bloc/chat_state.dart';

class MessageView extends StatefulWidget {
  const MessageView({super.key});

  @override
  State<MessageView> createState() => _MessageViewState();
}

class _MessageViewState extends State<MessageView> {
  final ScrollController _scrollController = ScrollController();

  int _previousMessageCount = 0;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChatBloc, ChatState>(
      listenWhen: (previous, current) {
        return previous.messages.length != current.messages.length ||
            previous.conversationId != current.conversationId;
      },
      listener: (context, state) {
        _scrollToBottom();
      },
      child: BlocBuilder<ChatBloc, ChatState>(
        builder: (context, state) {
          if (state.conversationId == null) {
            return const _ChatEmptyState();
          }

          if (state.messages.isEmpty) {
            return const _ConversationEmptyState();
          }

          if (_previousMessageCount != state.messages.length) {
            _previousMessageCount = state.messages.length;
          }

          return ListView.builder(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
            itemCount: state.messages.length,
            itemBuilder: (context, index) {
              final message = state.messages[index];

              final isUser = message.type == ChatMessageType.user;

              return _MessageItem(content: message.content, isUser: isUser);
            },
          );
        },
      ),
    );
  }
}

class _MessageItem extends StatelessWidget {
  final String content;
  final bool isUser;

  const _MessageItem({required this.content, required this.isUser});

  @override
  Widget build(BuildContext context) {
    if (isUser) {
      return _UserMessage(content: content);
    }

    return _AssistantMessage(content: content);
  }
}

class _UserMessage extends StatelessWidget {
  final String content;

  const _UserMessage({required this.content});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 720),
        margin: const EdgeInsets.only(left: 56, bottom: 20),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: SelectableText(
          content,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
      ),
    );
  }
}

class _AssistantMessage extends StatelessWidget {
  final String content;

  const _AssistantMessage({required this.content});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 850),
        margin: const EdgeInsets.only(right: 20, bottom: 28),
        child: MarkdownBody(
          data: content,
          selectable: true,
          onTapLink: (text, href, title) {
            if (href == null) {
              return;
            }

            launchUrl(Uri.parse(href), mode: LaunchMode.externalApplication);
          },
          styleSheet: _markdownStyle(context),
        ),
      ),
    );
  }

  MarkdownStyleSheet _markdownStyle(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colors = theme.colorScheme;

    return MarkdownStyleSheet(
      p: textTheme.bodyLarge?.copyWith(height: 1.6),

      h1: textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),

      h2: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),

      h3: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),

      h4: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),

      a: TextStyle(color: colors.primary, decoration: TextDecoration.underline),

      code: TextStyle(
        fontFamily: 'monospace',
        fontSize: textTheme.bodyMedium?.fontSize,
        color: colors.onSurface,
      ),

      codeblockDecoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),

      codeblockPadding: const EdgeInsets.all(14),

      blockquote: textTheme.bodyLarge?.copyWith(height: 1.5),

      blockquoteDecoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),

      blockquotePadding: const EdgeInsets.fromLTRB(14, 8, 14, 8),

      listBullet: textTheme.bodyLarge,

      tableHead: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),

      tableBody: textTheme.bodyMedium,

      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
    );
  }
}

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
