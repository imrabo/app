import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/di/locator.dart';
import '../../../core/services/activity/activity_event.dart';
import '../../../core/services/activity/activity_local_data_source.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  String _filter = 'all';
  String _query = '';
  late Future<List<ActivityEvent>> _events;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _events = locator<ActivityLocalDataSource>().list(type: _filter);
  }

  Future<void> _clearActivity() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear activity history?'),
        content: const Text(
          'This removes locally stored activity and diagnostic events. It does not change conversations, agents, or connector configuration.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear history'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await locator<ActivityLocalDataSource>().clear();
    if (mounted) setState(_reload);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const filters = ['all', 'chat', 'agent', 'tool', 'config', 'error'];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity and diagnostics'),
        actions: [
          IconButton(
            tooltip: 'Refresh activity',
            onPressed: () => setState(_reload),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Clear activity history',
            onPressed: _clearActivity,
            icon: const Icon(Icons.delete_sweep_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Search activity and diagnostic details',
                filled: true,
                fillColor: colors.surfaceContainerLow,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: colors.primary),
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: filters.map((value) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(value == 'all' ? 'All activity' : value[0].toUpperCase() + value.substring(1)),
                  selected: _filter == value,
                  onSelected: (_) => setState(() {
                    _filter = value;
                    _reload();
                  }),
                ),
              )).toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<ActivityEvent>>(
              future: _events,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, size: 36),
                          const SizedBox(height: 12),
                          const Text('Unable to load activity'),
                          Text(snapshot.error.toString(), textAlign: TextAlign.center),
                          TextButton(
                            onPressed: () => setState(_reload),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final entries = (snapshot.data ?? const <ActivityEvent>[])
                    .where((event) => '${event.title} ${event.type} ${event.status} ${event.details}'
                        .toLowerCase().contains(_query))
                    .toList();
                if (entries.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.history, size: 40, color: colors.onSurfaceVariant),
                          const SizedBox(height: 12),
                          Text('No matching activity', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            'Events from chats, agents, tools, and configuration changes will appear here.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => setState(_reload),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final event = entries[index];
                      final failed = event.status == 'error';
                      return Material(
                        color: colors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                        clipBehavior: Clip.antiAlias,
                        child: ExpansionTile(
                          leading: Icon(
                            failed ? Icons.error_outline : Icons.bolt_outlined,
                            color: failed ? colors.error : colors.primary,
                          ),
                          title: Text(event.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                          subtitle: Text(
                            '${event.type} · ${event.status} · ${event.createdAt.toLocal()}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Conversation: ${event.conversationId}', style: theme.textTheme.bodySmall),
                            ),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text('Request: ${event.requestId}', style: theme.textTheme.bodySmall),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colors.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: SelectableText(event.details.toString()),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: () => Clipboard.setData(
                                  ClipboardData(text: event.details.toString()),
                                ),
                                icon: const Icon(Icons.copy),
                                label: const Text('Copy details'),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
