import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:imrabo/core/theme/app_icons.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/services/audio/tts_service.dart';
import 'package:imrabo/features/chat/data/enums/chat_message_type_enum.dart';
import 'package:imrabo/features/chat/domain/entities/tool_execution.dart';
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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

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
            previous.toolExecutions.length != current.toolExecutions.length ||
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

          return ListView.builder(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
            itemCount: state.messages.length,
            itemBuilder: (context, index) {
              final message = state.messages[index];

              final isUser = message.type == ChatMessageType.user;

              // Match executions with the assistant message.
              final executions =
                  isUser
                        ? <ToolExecution>[]
                        : state.toolExecutions
                              .where(
                                (execution) =>
                                    execution.messageId == message.id,
                              )
                              .toList()
                    ..sort((a, b) => a.startedAt.compareTo(b.startedAt));

              return _MessageItem(
                key: ValueKey(message.id),
                content: message.content,
                isUser: isUser,
                executions: executions,
                metadata: message.metadata,
              );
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
  final List<ToolExecution> executions;
  final Map<String, dynamic>? metadata;

  const _MessageItem({
    super.key,
    required this.content,
    required this.isUser,
    required this.executions,
    required this.metadata,
  });

  @override
  Widget build(BuildContext context) {
    if (isUser) {
      final rawAttachments = metadata?['attachments'];
      final attachments = rawAttachments is List
          ? rawAttachments
                .whereType<Map>()
                .map((item) => Map<String, dynamic>.from(item))
                .toList()
          : const <Map<String, dynamic>>[];
      return _UserMessage(content: content, attachments: attachments);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (executions.isNotEmpty) _ToolActivityGroup(executions: executions),

        _AssistantMessage(content: content),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Tool activity group
// -----------------------------------------------------------------------------

class _ToolActivityGroup extends StatelessWidget {
  final List<ToolExecution> executions;

  const _ToolActivityGroup({required this.executions});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final hasRunning = executions.any(
      (execution) => !execution.isCompleted && !execution.hasError,
    );

    final hasErrors = executions.any((execution) => execution.hasError);

    final successCount = executions
        .where((execution) => execution.isCompleted && !execution.hasError)
        .length;

    final runningCount = executions
        .where((execution) => !execution.isCompleted && !execution.hasError)
        .length;

    final failedCount = executions
        .where((execution) => execution.hasError)
        .length;

    final statusColor = hasErrors
        ? colorScheme.error
        : hasRunning
        ? colorScheme.primary
        : colorScheme.tertiary;

    final statusText = hasRunning
        ? 'Running'
        : hasErrors
        ? 'Completed with errors'
        : 'Completed';

    return Container(
      margin: const EdgeInsets.only(right: 12, bottom: 12),
      constraints: const BoxConstraints(maxWidth: 850),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: 0.35),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: hasRunning,
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          leading: Container(
            height: 36,
            width: 36,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              hasRunning ? AppIcons.syncRounded : AppIcons.terminalRounded,
              color: statusColor,
              size: 19,
            ),
          ),
          title: Text(
            _activityTitle(executions.length),
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                if (hasRunning)
                  SizedBox(
                    height: 10,
                    width: 10,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.7,
                      color: statusColor,
                    ),
                  )
                else
                  Icon(
                    hasErrors
                        ? AppIcons.warningAmberRounded
                        : AppIcons.checkCircleOutlineRounded,
                    size: 13,
                    color: statusColor,
                  ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '$statusText · ${executions.length} ${executions.length == 1 ? 'tool' : 'tools'}',
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(color: statusColor),
                  ),
                ),
              ],
            ),
          ),
          children: [
            const Divider(height: 1),
            const SizedBox(height: 10),

            ...executions.map(
              (execution) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _ToolExecutionTile(execution: execution),
              ),
            ),

            if (executions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Row(
                  children: [
                    _ExecutionSummary(
                      icon: AppIcons.checkCircleOutline,
                      count: successCount,
                      color: colorScheme.tertiary,
                    ),
                    const SizedBox(width: 14),
                    _ExecutionSummary(
                      icon: AppIcons.sync,
                      count: runningCount,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 14),
                    _ExecutionSummary(
                      icon: AppIcons.errorOutline,
                      count: failedCount,
                      color: colorScheme.error,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _activityTitle(int count) {
    return count == 1 ? 'Used 1 tool' : 'Used $count tools';
  }
}

class _ExecutionSummary extends StatelessWidget {
  final IconData icon;
  final int count;
  final Color color;

  const _ExecutionSummary({
    required this.icon,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 4),
        Text(
          '$count',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Individual tool execution
// -----------------------------------------------------------------------------

class _ToolExecutionTile extends StatelessWidget {
  final ToolExecution execution;

  const _ToolExecutionTile({required this.execution});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final running = !execution.isCompleted && !execution.hasError;

    final statusColor = execution.hasError
        ? colors.error
        : running
        ? colors.primary
        : colors.tertiary;

    final statusText = execution.hasError
        ? 'Failed'
        : running
        ? 'Running'
        : 'Success';

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: running || execution.hasError,
          tilePadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 1),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          leading: Icon(
            _toolIcon(execution.toolName),
            color: colors.onSurfaceVariant,
            size: 19,
          ),
          title: Text(
            _formatToolName(execution.toolName),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                if (running)
                  SizedBox(
                    height: 10,
                    width: 10,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      color: statusColor,
                    ),
                  )
                else
                  Icon(
                    execution.hasError
                        ? AppIcons.errorOutline
                        : AppIcons.checkCircleOutline,
                    size: 12,
                    color: statusColor,
                  ),
                const SizedBox(width: 5),
                Text(
                  statusText,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: statusColor,
                  ),
                ),
                if (execution.completedAt != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    _durationLabel(execution),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          children: [
            _DetailSection(
              title: 'ARGUMENTS',
              value: _prettyJson(execution.arguments),
            ),

            if (execution.hasError)
              _DetailSection(
                title: 'ERROR',
                value: execution.error ?? 'Unknown error',
                isError: true,
              )
            else if (execution.result != null)
              _DetailSection(
                title: 'RESULT',
                value: _prettyJson(execution.result),
              ),

            if (running)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 13,
                      height: 13,
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Waiting for tool response...',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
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

  IconData _toolIcon(String name) {
    final value = name.toLowerCase();

    if (value.contains('github')) return AppIcons.codeRounded;
    if (value.contains('search')) return AppIcons.searchRounded;
    if (value.contains('file')) return AppIcons.descriptionOutlined;
    if (value.contains('browser') || value.contains('web')) {
      return AppIcons.languageRounded;
    }
    if (value.contains('database')) return AppIcons.storageRounded;

    return AppIcons.buildCircleOutlined;
  }

  String _formatToolName(String name) {
    final parts = name.split('_');

    if (parts.length <= 2) return name;

    return parts.skip(2).join(' ').replaceAll('-', ' ');
  }

  String _prettyJson(dynamic value) {
    if (value == null) return 'No result';

    try {
      const encoder = JsonEncoder.withIndent('  ');
      return encoder.convert(value);
    } catch (_) {
      return value.toString();
    }
  }

  String _durationLabel(ToolExecution execution) {
    final end = execution.completedAt;
    if (end == null) return '';

    final duration = end.difference(execution.startedAt);
    if (duration.inMilliseconds < 1000) {
      return '${duration.inMilliseconds} ms';
    }

    return '${(duration.inMilliseconds / 1000).toStringAsFixed(1)} s';
  }
}

// -----------------------------------------------------------------------------
// Execution detail
// -----------------------------------------------------------------------------

class _DetailSection extends StatelessWidget {
  final String title;
  final String value;
  final bool isError;

  const _DetailSection({
    required this.title,
    required this.value,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isError ? colors.error : colors.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: isError
                  ? colors.errorContainer.withValues(alpha: 0.35)
                  : colors.surfaceContainerHighest.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
                height: 1.5,
                color: isError ? colors.error : colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// User message
// -----------------------------------------------------------------------------

class _UserMessage extends StatelessWidget {
  final String content;
  final List<Map<String, dynamic>> attachments;

  const _UserMessage({required this.content, this.attachments = const []});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 720),
        margin: const EdgeInsets.only(left: 48, bottom: 20),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (content.isNotEmpty)
              SelectableText(
                content,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(height: 1.5),
              ),
            if (attachments.isNotEmpty) ...[
              if (content.isNotEmpty) const SizedBox(height: 10),
              ...attachments.map((attachment) {
                final name = attachment['name']?.toString() ?? 'Attachment';
                final filePath = attachment['path']?.toString();
                final mime = attachment['mimeType']?.toString() ?? '';
                if (mime.startsWith('image/') && filePath != null) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(filePath),
                        width: 220,
                        height: 150,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _AttachmentLabel(
                          name: name,
                          icon: AppIcons.brokenImageOutlined,
                        ),
                      ),
                    ),
                  );
                }
                final icon = mime.startsWith('video/')
                    ? AppIcons.videoFileOutlined
                    : AppIcons.insertDriveFileOutlined;
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _AttachmentLabel(name: name, icon: icon),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Assistant message
// -----------------------------------------------------------------------------

class _AttachmentLabel extends StatelessWidget {
  final String name;
  final IconData icon;

  const _AttachmentLabel({required this.name, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 260),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _OsmMapResultCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _OsmMapResultCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final lat = _asDouble(data['lat']);
    final lon = _asDouble(data['lon']);
    if (lat == null ||
        lat < -90 ||
        lat > 90 ||
        lon == null ||
        lon < -180 ||
        lon > 180) {
      return const SizedBox.shrink();
    }
    final zoom = (_asDouble(data['zoom'])?.round() ?? 16).clamp(2, 19);
    final mapUri = Uri.https('www.openstreetmap.org', '/', {
      'mlat': lat.toString(),
      'mlon': lon.toString(),
    }).replace(fragment: 'map=$zoom/$lat/$lon');
    final title = data['title']?.toString().trim();
    final description = data['description']?.toString().trim();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 84,
            width: double.infinity,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Center(child: Icon(AppIcons.mapOutlined, size: 40)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title == null || title.isEmpty ? 'Map location' : title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (description != null && description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(description),
                ],
                const SizedBox(height: 4),
                Text(
                  '${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.tonalIcon(
                    onPressed: () =>
                        launchUrl(mapUri, mode: LaunchMode.externalApplication),
                    icon: const Icon(AppIcons.openInNew, size: 16),
                    label: const Text('Open in OpenStreetMap'),
                  ),
                ),
                const Text(
                  'Map data © OpenStreetMap contributors',
                  style: TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double? _asDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }
}

class _InteractiveActionCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _InteractiveActionCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final title = data['title']?.toString().trim() ?? '';
    final description = data['description']?.toString().trim() ?? '';
    final label = data['action_label']?.toString().trim() ?? 'Open';
    final uri = Uri.tryParse(data['url']?.toString() ?? '');
    if (title.isEmpty ||
        uri == null ||
        !{'http', 'https'}.contains(uri.scheme) ||
        uri.host.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(
              AppIcons.openInNew,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () =>
                  launchUrl(uri, mode: LaunchMode.externalApplication),
              child: Text(label.isEmpty ? 'Open' : label),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssistantMessage extends StatefulWidget {
  final String content;
  const _AssistantMessage({required this.content});
  @override
  State<_AssistantMessage> createState() => _AssistantMessageState();
}

class _AssistantMessageState extends State<_AssistantMessage> {
  bool _speaking = false;

  Future<void> _toggleSpeech(String text) async {
    final tts = locator<TtsService>();
    if (_speaking) {
      await tts.stop();
      if (mounted) setState(() => _speaking = false);
      return;
    }
    try {
      await tts.initialize();
      if (!mounted) return;
      setState(() => _speaking = true);
      await tts.speak(text);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not read the response aloud: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _speaking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.content;
    final mapPattern = RegExp(r'```osm_map\s*([\s\S]*?)```');
    final cardPattern = RegExp(r'```imrabo_card\s*([\s\S]*?)```');
    final maps = _extractBlocks(mapPattern, content);
    final cards = _extractBlocks(cardPattern, content);
    final markdown = content
        .replaceAll(mapPattern, '')
        .replaceAll(cardPattern, '')
        .trim();
    final speechText = markdown
        .replaceAll(RegExp(r'[*#>`_~]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 760),
        margin: const EdgeInsets.only(right: 12, bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...maps.map((data) => _OsmMapResultCard(data: data)),
            ...cards.map((data) => _InteractiveActionCard(data: data)),
            if (markdown.isNotEmpty)
              MarkdownBody(
                data: markdown,
                selectable: true,
                onTapLink: (text, href, title) async {
                  if (href == null) return;
                  final uri = Uri.tryParse(href);
                  if (uri == null || !{'http', 'https'}.contains(uri.scheme)) {
                    return;
                  }
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                styleSheet: _markdownStyle(context),
              ),
            if (speechText.isNotEmpty)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Copy response',
                    visualDensity: VisualDensity.compact,
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: markdown));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Response copied'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: const Icon(AppIcons.copyOutlined, size: 18),
                  ),
                  IconButton(
                    tooltip: 'Share response',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => SharePlus.instance.share(
                      ShareParams(text: markdown),
                    ),
                    icon: const Icon(AppIcons.shareOutlined, size: 18),
                  ),
                  TextButton.icon(
                    onPressed: () => _toggleSpeech(speechText),
                    icon: Icon(
                      _speaking
                          ? AppIcons.stopCircleOutlined
                          : AppIcons.volumeUpOutlined,
                      size: 18,
                    ),
                    label: Text(_speaking ? 'Stop reading' : 'Read aloud'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _extractBlocks(RegExp pattern, String content) {
    final result = <Map<String, dynamic>>[];
    for (final match in pattern.allMatches(content)) {
      final raw = match.group(1);
      if (raw == null) continue;
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) result.add(Map<String, dynamic>.from(decoded));
      } catch (_) {
        // Keep surrounding assistant text visible when a widget payload is invalid.
      }
    }
    return result;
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
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.35)),
      ),
      codeblockPadding: const EdgeInsets.all(14),
      blockquote: textTheme.bodyLarge?.copyWith(height: 1.5),
      blockquoteDecoration: BoxDecoration(
        color: colors.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border(left: BorderSide(color: colors.outlineVariant, width: 3)),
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

// -----------------------------------------------------------------------------
// Empty states
// -----------------------------------------------------------------------------

class _ChatEmptyState extends StatelessWidget {
  const _ChatEmptyState();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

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
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                AppIcons.autoAwesomeRounded,
                size: 32,
                color: colors.onPrimaryContainer,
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
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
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
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(AppIcons.chatOutlined, size: 42, color: colors.onSurfaceVariant),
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
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
