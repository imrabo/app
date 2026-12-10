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
  String filter = 'all', query = '';
  late Future<List<ActivityEvent>> events;
  @override
  void initState() {
    super.initState();
    reload();
  }

  void reload() =>
      events = locator<ActivityLocalDataSource>().list(type: filter);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Activity'),
      actions: [
        IconButton(
          onPressed: () => setState(reload),
          icon: const Icon(Icons.refresh),
        ),
        IconButton(
          onPressed: () async {
            await locator<ActivityLocalDataSource>().clear();
            setState(reload);
          },
          icon: const Icon(Icons.delete_sweep_outlined),
        ),
      ],
    ),
    body: Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            onChanged: (v) => setState(() => query = v.toLowerCase()),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search activity details',
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['all', 'chat', 'agent', 'tool', 'config', 'error']
                .map(
                  (v) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(v),
                      selected: filter == v,
                      onSelected: (_) => setState(() {
                        filter = v;
                        reload();
                      }),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        Expanded(
          child: FutureBuilder<List<ActivityEvent>>(
            future: events,
            builder: (context, s) {
              if (!s.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final list = s.data!
                  .where(
                    (e) => '${e.title} ${e.type} ${e.status} ${e.details}'
                        .toLowerCase()
                        .contains(query),
                  )
                  .toList();
              if (list.isEmpty) {
                return const Center(child: Text('No activity recorded'));
              }
              return RefreshIndicator(
                onRefresh: () async => setState(reload),
                child: ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final e = list[i];
                    return Card(
                      child: ExpansionTile(
                        leading: Icon(
                          e.status == 'error'
                              ? Icons.error_outline
                              : Icons.bolt_outlined,
                        ),
                        title: Text(e.title),
                        subtitle: Text(
                          '${e.type} · ${e.status} · ${e.createdAt.toLocal()}',
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Conversation: ${e.conversationId}'),
                                Text('Request: ${e.requestId}'),
                                SelectableText(e.details.toString()),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton.icon(
                                    onPressed: () => Clipboard.setData(
                                      ClipboardData(text: e.details.toString()),
                                    ),
                                    icon: const Icon(Icons.copy),
                                    label: const Text('Copy details'),
                                  ),
                                ),
                              ],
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
