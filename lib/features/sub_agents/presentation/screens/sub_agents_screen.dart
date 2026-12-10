import 'package:flutter/material.dart';
import 'package:imrabo/core/theme/app_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/widgets/help_app_bar_action.dart';
import 'package:imrabo/routes.dart';

import '../../domain/entities/sub_agent_definition.dart';
import '../bloc/sub_agents_bloc.dart';
import 'sub_agent_editor_screen.dart';
import 'sub_agent_json_import_screen.dart';

class SubAgentsScreen extends StatelessWidget {
  const SubAgentsScreen({super.key});
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => locator<SubAgentsBloc>()..add(const LoadSubAgents()),
    child: const _SubAgentsView(),
  );
}

class _SubAgentsView extends StatefulWidget {
  const _SubAgentsView();

  @override
  State<_SubAgentsView> createState() => _SubAgentsViewState();
}

class _SubAgentsViewState extends State<_SubAgentsView> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Sub-Agents'),
      actions: [
        const HelpAppBarAction(),
        IconButton(
          tooltip: 'Sub-Agent marketplace',
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.subAgentMarketplace),
          icon: const Icon(AppIcons.storefrontOutlined),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _openEditor(context),
      icon: const Icon(AppIcons.add),
      label: const Text('Create agent'),
    ),
    body: BlocBuilder<SubAgentsBloc, SubAgentsState>(
      builder: (context, state) {
        if (state.loading && state.agents.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.agents.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (state.error != null)
                    Text(
                      state.error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  const Icon(AppIcons.smartToyOutlined, size: 48),
                  const SizedBox(height: 12),
                  const Text('No sub-agents configured'),
                  const SizedBox(height: 6),
                  const Text(
                    'Create a specialist, import JSON, or browse the marketplace.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => _import(context),
                    icon: const Icon(AppIcons.code),
                    label: const Text('Import JSON'),
                  ),
                ],
              ),
            ),
          );
        }
        final visibleAgents = state.agents.where((agent) {
          final query = _query.trim().toLowerCase();
          return query.isEmpty ||
              agent.name.toLowerCase().contains(query) ||
              agent.description.toLowerCase().contains(query) ||
              agent.capabilities.any((item) => item.toLowerCase().contains(query));
        }).toList();

        if (visibleAgents.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(AppIcons.searchOffOutlined, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'No matching assistants',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  const Text('Try another name or capability.'),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search assistants and capabilities',
                prefixIcon: const Icon(AppIcons.searchRounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(AppIcons.closeRounded),
                      ),
              ),
            ),
            const SizedBox(height: 14),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  state.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Text(
              '${visibleAgents.length} assistants',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            ...visibleAgents.map(
              (agent) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Material(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => _openEditor(context, existing: agent),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              agent.name.trim().isEmpty
                                  ? 'A'
                                  : agent.name.trim().substring(0, 1).toUpperCase(),
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Theme.of(context).colorScheme.onSecondaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  agent.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  agent.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Wrap(
                                  spacing: 5,
                                  runSpacing: 4,
                                  children: agent.capabilities.take(3).map((capability) =>
                                    Chip(
                                      visualDensity: VisualDensity.compact,
                                      label: Text(capability),
                                      padding: EdgeInsets.zero,
                                    ),
                                  ).toList(),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: agent.enabled,
                                onChanged: (value) => context.read<SubAgentsBloc>().add(
                                  ToggleSubAgent(agent.id, value),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Export JSON',
                                icon: const Icon(AppIcons.iosShare, size: 18),
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _export(context, agent),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => _import(context),
              icon: const Icon(AppIcons.fileDownloadOutlined),
              label: const Text('Import JSON'),
            ),
          ],
        );
      },
    ),
  );
  Future<void> _openEditor(
    BuildContext context, {
    SubAgentDefinition? existing,
  }) async {
    final bloc = context.read<SubAgentsBloc>();
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubAgentEditorScreen(bloc: bloc, existing: existing),
      ),
    );
  }

  Future<void> _export(BuildContext context, SubAgentDefinition agent) async {
    final value = agent.exportJson();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Export ${agent.name}'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(child: SelectableText(value)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: value));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            icon: const Icon(AppIcons.copy),
            label: const Text('Copy JSON'),
          ),
        ],
      ),
    );
  }

  Future<void> _import(BuildContext context) async {
    final value = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const SubAgentJsonImportScreen()),
    );
    if (value == null || !context.mounted) return;
    context.read<SubAgentsBloc>().add(ImportSubAgent(value));
  }
}
