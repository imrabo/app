import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:imrabo/core/theme/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/services/permissions/permission_service.dart';
import 'package:imrabo/core/services/voice/speech_to_text_service.dart';
import 'package:imrabo/core/widgets/app_toaster.dart';
import 'package:imrabo/core/widgets/help_app_bar_action.dart';
import 'package:imrabo/features/chat/data/enums/chat_message_type_enum.dart';
import 'package:imrabo/features/chat/domain/entities/chat_message.dart';
import 'package:imrabo/features/conversation/presentation/bloc/conversation_bloc.dart';
import 'package:imrabo/features/conversation/presentation/bloc/conversation_event.dart';
import 'package:imrabo/features/conversation/presentation/bloc/conversation_state.dart';
import 'package:imrabo/features/conversation/presentation/widgets/conversation_drawer.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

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
  final List<Map<String, dynamic>> _attachments = [];
  bool _isVoiceListening = false;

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
    if (_isVoiceListening) {
      locator<SpeechToTextService>().cancelListening();
    }
    super.dispose();
  }

  void _sendMessage() {
    final content = _messageController.text.trim();

    final conversationId = context
        .read<ConversationBloc>()
        .state
        .selectedConversation
        ?.id;

    if ((content.isEmpty && _attachments.isEmpty) || conversationId == null) {
      return;
    }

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
          metadata: _attachments.isEmpty
              ? null
              : {'attachments': List<Map<String, dynamic>>.from(_attachments)},
        ),
      ),
    );

    _messageController.clear();
    setState(_attachments.clear);
    _messageFocusNode.requestFocus();
  }

  Future<void> _toggleVoiceInput() async {
    final speech = locator<SpeechToTextService>();
    if (_isVoiceListening) {
      await speech.stopListening();
      if (mounted) setState(() => _isVoiceListening = false);
      return;
    }

    try {
      final permissions = locator<PermissionService>();
      var permission = await permissions.check(AppPermission.microphone);
      if (permission != AppPermissionStatus.granted &&
          permission != AppPermissionStatus.limited) {
        permission = await permissions.request(AppPermission.microphone);
      }
      if (permission != AppPermissionStatus.granted &&
          permission != AppPermissionStatus.limited) {
        if (mounted) {
          AppToast.error(
            context,
            'Microphone permission is required for voice input.',
          );
        }
        return;
      }

      await speech.initialize();
      if (!mounted) return;
      setState(() => _isVoiceListening = true);
      await speech.startListening(
        listenFor: const Duration(seconds: 60),
        pauseFor: const Duration(seconds: 3),
        onResult: (text, isFinal) {
          if (!mounted) return;
          setState(() {
            _messageController.value = TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: text.length),
            );
            if (isFinal) _isVoiceListening = false;
          });
          if (isFinal) {
            speech.stopListening();
            AppToast.success(
              context,
              'Voice input transcribed. Review and send your message.',
            );
          }
        },
      );
    } catch (error) {
      if (mounted) {
        setState(() => _isVoiceListening = false);
        AppToast.error(context, 'Voice input could not start: $error');
      }
    }
  }

  Future<void> _pickAttachments() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(AppIcons.folderOpenOutlined),
              title: const Text('Choose files'),
              subtitle: const Text(
                'Images, videos, documents, and other files',
              ),
              onTap: () => Navigator.pop(context, 'files'),
            ),
            ListTile(
              leading: const Icon(AppIcons.cameraAltOutlined),
              title: const Text('Take photo'),
              onTap: () => Navigator.pop(context, 'photo'),
            ),
            ListTile(
              leading: const Icon(AppIcons.videocamOutlined),
              title: const Text('Record video'),
              onTap: () => Navigator.pop(context, 'video'),
            ),
          ],
        ),
      ),
    );

    if (action == 'files') {
      await _pickFiles();
      return;
    }
    if (action == 'photo') {
      await _capturePhoto();
      return;
    }
    if (action == 'video') {
      await _captureVideo();
      return;
    }
  }

  Future<Directory> _attachmentDirectory() async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory(
      path.join(documents.path, 'imrabo', 'chat_attachments'),
    );
    await directory.create(recursive: true);
    return directory;
  }

  Future<void> _storeAttachment({
    required String sourcePath,
    required String name,
    required int sizeBytes,
  }) async {
    if (sizeBytes > 50 * 1024 * 1024) {
      if (mounted) {
        AppToast.error(context, '$name exceeds the 50 MB attachment limit.');
      }
      return;
    }
    final directory = await _attachmentDirectory();
    final extension = path.extension(name).replaceFirst('.', '').toLowerCase();
    final safeName = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final destination = path.join(
      directory.path,
      '${DateTime.now().microsecondsSinceEpoch}_$safeName',
    );
    final copied = await File(sourcePath).copy(destination);
    if (!mounted) return;
    setState(() {
      _attachments.add({
        'name': name,
        'path': copied.path,
        'extension': extension,
        'mimeType': _mimeType(extension),
        'sizeBytes': sizeBytes,
      });
    });
  }

  Future<void> _pickFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.any,
        withData: false,
      );
      if (result == null || !mounted) return;
      for (final picked in result.files) {
        final sourcePath = picked.path;
        if (sourcePath == null || sourcePath.isEmpty) continue;
        await _storeAttachment(
          sourcePath: sourcePath,
          name: picked.name,
          sizeBytes: picked.size,
        );
      }
      if (mounted) {
        AppToast.success(context, 'Selected files were added to the message.');
      }
    } catch (error) {
      if (mounted) AppToast.error(context, 'Could not attach files: $error');
    }
  }

  Future<void> _capturePhoto() async {
    try {
      final captured = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 90,
      );
      if (captured == null) return;
      await _storeAttachment(
        sourcePath: captured.path,
        name: captured.name,
        sizeBytes: await captured.length(),
      );
    } catch (error) {
      if (mounted) {
        AppToast.error(
          context,
          'Could not capture a photo. Check camera permission and device support: $error',
        );
      }
    }
  }

  Future<void> _captureVideo() async {
    try {
      final captured = await ImagePicker().pickVideo(
        source: ImageSource.camera,
        maxDuration: const Duration(seconds: 60),
      );
      if (captured == null) return;
      await _storeAttachment(
        sourcePath: captured.path,
        name: captured.name,
        sizeBytes: await captured.length(),
      );
    } catch (error) {
      if (mounted) {
        AppToast.error(
          context,
          'Could not record video. Check camera/microphone permission and device support: $error',
        );
      }
    }
  }

  String _mimeType(String extension) => switch (extension) {
    'png' => 'image/png',
    'jpg' || 'jpeg' => 'image/jpeg',
    'gif' => 'image/gif',
    'webp' => 'image/webp',
    'bmp' => 'image/bmp',
    'svg' => 'image/svg+xml',
    'mp4' || 'm4v' => 'video/mp4',
    'mov' => 'video/quicktime',
    'webm' => 'video/webm',
    'pdf' => 'application/pdf',
    'json' => 'application/json',
    'csv' => 'text/csv',
    'txt' || 'md' => 'text/plain',
    _ => 'application/octet-stream',
  };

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
              icon: const Icon(AppIcons.menuRounded),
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
            const HelpAppBarAction(),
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
              icon: const Icon(AppIcons.refreshRounded),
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

                  if (_attachments.isNotEmpty)
                    _PendingAttachments(
                      attachments: _attachments,
                      onRemove: (index) =>
                          setState(() => _attachments.removeAt(index)),
                    ),

                  // Message composer.
                  _MessageComposer(
                    controller: _messageController,
                    focusNode: _messageFocusNode,
                    onSend: _sendMessage,
                    onPromptSelected: _usePrompt,
                    onPickAttachments: _pickAttachments,
                    onToggleVoice: _toggleVoiceInput,
                    isVoiceListening: _isVoiceListening,
                    hasAttachments: _attachments.isNotEmpty,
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
  final VoidCallback onPickAttachments;
  final VoidCallback onToggleVoice;
  final bool isVoiceListening;
  final bool hasAttachments;
  final bool enabled;
  final bool isSending;

  const _MessageComposer({
    required this.controller,
    required this.focusNode,
    required this.onSend,
    required this.onPromptSelected,
    required this.onPickAttachments,
    required this.onToggleVoice,
    required this.isVoiceListening,
    required this.hasAttachments,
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
    final colors = theme.colorScheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (context, value, child) {
                    if (value.text.trim().isNotEmpty || !enabled) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _prompts.map((prompt) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ActionChip(
                                label: Text(prompt),
                                avatar: Icon(
                                  AppIcons.autoAwesomeRounded,
                                  size: 15,
                                  color: colors.onSurfaceVariant,
                                ),
                                backgroundColor: colors.surfaceContainerLow,
                                side: BorderSide(
                                  color: colors.outlineVariant.withValues(alpha: 0.45),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                onPressed: () {
                                  onPromptSelected(switch (prompt) {
                                    'Explain something' => 'Explain this topic to me: ',
                                    'Help me write' => 'Help me write: ',
                                    'Summarize this' => 'Summarize the following: ',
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
                AnimatedBuilder(
                  animation: focusNode,
                  builder: (context, child) {
                    final focused = focusNode.hasFocus;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.fromLTRB(14, 10, 8, 8),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: focused
                              ? colors.primary.withValues(alpha: 0.55)
                              : colors.outlineVariant.withValues(alpha: 0.45),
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
                                  ? 'Ask ImRabo anything...'
                                  : isSending
                                      ? 'ImRabo is thinking...'
                                      : 'Select a conversation to start',
                              hintStyle: TextStyle(color: colors.onSurfaceVariant),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              isDense: true,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 5,
                                horizontal: 1,
                              ),
                            ),
                            style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _ComposerIconButton(
                                tooltip: 'Add attachment',
                                onPressed: enabled ? onPickAttachments : null,
                                icon: AppIcons.addRounded,
                              ),
                              const Spacer(),
                              _ComposerIconButton(
                                tooltip: isVoiceListening ? 'Stop voice input' : 'Start voice input',
                                onPressed: enabled ? onToggleVoice : null,
                                icon: isVoiceListening
                                    ? AppIcons.stopRounded
                                    : AppIcons.micNoneRounded,
                                foregroundColor: isVoiceListening ? colors.error : null,
                              ),
                              const SizedBox(width: 8),
                              ValueListenableBuilder<TextEditingValue>(
                                valueListenable: controller,
                                builder: (context, value, child) {
                                  final canSend = enabled &&
                                      (value.text.trim().isNotEmpty || hasAttachments);
                                  return IconButton.filled(
                                    tooltip: isSending ? 'Sending message' : 'Send message',
                                    onPressed: canSend ? onSend : null,
                                    style: IconButton.styleFrom(
                                      minimumSize: const Size(44, 44),
                                      maximumSize: const Size(44, 44),
                                      padding: EdgeInsets.zero,
                                      backgroundColor: colors.primary,
                                      foregroundColor: colors.onPrimary,
                                      disabledBackgroundColor: colors.surfaceContainerHighest,
                                      disabledForegroundColor: colors.onSurfaceVariant,
                                    ),
                                    icon: isSending
                                        ? const SizedBox(
                                            width: 18,
                                            height: 18,
                                            child: CircularProgressIndicator(strokeWidth: 2),
                                          )
                                        : const Icon(AppIcons.arrowUpwardRounded, size: 21),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 7),
                Center(
                  child: Text(
                    'ImRabo can make mistakes. Verify important information.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.onSurfaceVariant.withValues(alpha: 0.75),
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

class _ComposerIconButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback? onPressed;
  final IconData icon;
  final Color? foregroundColor;

  const _ComposerIconButton({
    required this.tooltip,
    required this.onPressed,
    required this.icon,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      color: foregroundColor ?? colors.onSurfaceVariant,
      icon: Icon(icon, size: 21),
      constraints: const BoxConstraints.tightFor(width: 40, height: 40),
      padding: EdgeInsets.zero,
    );
  }
}

class _PendingAttachments extends StatelessWidget {
  final List<Map<String, dynamic>> attachments;
  final ValueChanged<int> onRemove;

  const _PendingAttachments({
    required this.attachments,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        scrollDirection: Axis.horizontal,
        itemCount: attachments.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final item = attachments[index];
          final mimeType = item['mimeType']?.toString() ?? '';
          final isImage = mimeType.startsWith('image/');
          final filePath = item['path']?.toString() ?? '';
          final fileName = item['name']?.toString() ?? 'Attachment';
          final sizeBytes = item['sizeBytes'] is int
              ? item['sizeBytes'] as int
              : 0;
          final sizeLabel = sizeBytes >= 1024 * 1024
              ? '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB'
              : '${(sizeBytes / 1024).ceil()} KB';
          return Container(
            width: 220,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    width: 38,
                    height: 38,
                    child: isImage && filePath.isNotEmpty
                        ? Image.file(
                            File(filePath),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const Icon(AppIcons.brokenImageOutlined),
                          )
                        : Container(
                            color: Theme.of(context).colorScheme.surfaceContainerHighest,
                            alignment: Alignment.center,
                            child: Icon(
                              mimeType.startsWith('video/')
                                  ? AppIcons.movieOutlined
                                  : AppIcons.insertDriveFileOutlined,
                              size: 19,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        sizeLabel,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove $fileName',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints.tightFor(width: 30, height: 34),
                  padding: EdgeInsets.zero,
                  onPressed: () => onRemove(index),
                  icon: const Icon(AppIcons.closeRounded, size: 17),
                ),
              ],
            ),
          );
        },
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
              AppIcons.errorOutlineRounded,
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
            IconButton(
              tooltip: 'Dismiss error',
              visualDensity: VisualDensity.compact,
              onPressed: () => context.read<ChatBloc>().add(
                const ClearChatError(),
              ),
              icon: Icon(
                AppIcons.closeRounded,
                size: 18,
                color: colorScheme.onErrorContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
