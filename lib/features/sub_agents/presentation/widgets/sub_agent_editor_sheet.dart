// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_local_data_source.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';
import 'package:uuid/uuid.dart';

import '../../domain/entities/sub_agent_definition.dart';
import '../bloc/sub_agents_bloc.dart';

class SubAgentEditorSheet extends StatefulWidget {
  final SubAgentDefinition? existing;
  const SubAgentEditorSheet({super.key, this.existing});
  @override
  State<SubAgentEditorSheet> createState() => _SubAgentEditorSheetState();
}

class _SubAgentEditorSheetState extends State<SubAgentEditorSheet> {
  late final TextEditingController name, description, instructions;
  final capabilities = <String>{};
  final mcpServerIds = <String>{};
  List<McpServerConfig> mcpServers = const [];
  String llmMode = 'inherit', memoryMode = 'hybrid';
  int maxIterations = 15, timeout = 120;
  @override
  void initState() {
    super.initState();
    _loadMcpServers();
    final a = widget.existing;
    name = TextEditingController(text: a?.name ?? '');
    description = TextEditingController(text: a?.description ?? '');
    instructions = TextEditingController(text: a?.instructions ?? '');
    if (a != null) {
      capabilities
        ..clear()
        ..addAll(a.capabilities);
      llmMode = a.llmMode;
      memoryMode = a.memoryMode;
      maxIterations = a.maxIterations;
      timeout = a.timeoutSeconds;
    }
  }

  Future<void> _loadMcpServers() async {
    try {
      final servers = (await locator<McpLocalDataSource>().getServers())
          .where((server) => server.enabled)
          .toList();
      if (!mounted) return;
      setState(() {
        mcpServers = servers;
        mcpServerIds.addAll(widget.existing?.mcpServerIds ?? const []);
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    name.dispose();
    description.dispose();
    instructions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      left: 20,
      right: 20,
      top: 20,
      bottom: MediaQuery.of(context).viewInsets.bottom + 20,
    ),
    child: SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.existing == null ? 'Create sub-agent' : 'Edit sub-agent',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Agent name'),
          ),
          TextField(
            controller: description,
            minLines: 2,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description and capabilities',
            ),
          ),
          TextField(
            controller: instructions,
            minLines: 4,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'Markdown instructions',
            ),
          ),
          const SizedBox(height: 12),
          const Text('LLM profile'),
          RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            value: 'inherit',
            groupValue: llmMode,
            onChanged: (v) => setState(() => llmMode = v!),
            title: const Text('Inherit Main Agent model'),
          ),
          const Text(
            'Custom LLM profile selection will be enabled in a later iteration. JSON manifests currently support inherited model configuration.',
          ),
          const Text(
            'Available built-in tools (only selected tools are exposed)',
          ),
          ...locator<ToolRegistry>().all.map(
            (tool) => CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: capabilities.contains(tool.name),
              title: Text(tool.name),
              subtitle: Text(
                tool.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onChanged: (x) => setState(
                () => x!
                    ? capabilities.add(tool.name)
                    : capabilities.remove(tool.name),
              ),
            ),
          ),
          if (mcpServers.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Allowed MCP servers'),
            ...mcpServers.map(
              (server) => CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: mcpServerIds.contains(server.id),
                title: Text(server.name),
                subtitle: Text(
                  server.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onChanged: (v) => setState(
                  () => v!
                      ? mcpServerIds.add(server.id)
                      : mcpServerIds.remove(server.id),
                ),
              ),
            ),
          ],
          DropdownButtonFormField<String>(
            value: memoryMode,
            decoration: const InputDecoration(labelText: 'Memory policy'),
            items: const [
              DropdownMenuItem(value: 'shared', child: Text('Shared')),
              DropdownMenuItem(
                value: 'isolated',
                child: Text('Isolated working memory'),
              ),
              DropdownMenuItem(value: 'hybrid', child: Text('Hybrid')),
            ],
            onChanged: (v) => setState(() => memoryMode = v ?? memoryMode),
          ),
          DropdownButtonFormField<int>(
            value: maxIterations,
            decoration: const InputDecoration(labelText: 'Maximum tool turns'),
            items: List<int>.generate(100, (i) => i + 1)
                .map((v) => DropdownMenuItem(value: v, child: Text('$v')))
                .toList(),
            onChanged: (v) =>
                setState(() => maxIterations = v ?? maxIterations),
          ),
          DropdownButtonFormField<int>(
            value: timeout,
            decoration: const InputDecoration(labelText: 'Timeout'),
            items: [30, 60, 120, 300, 600]
                .map(
                  (v) => DropdownMenuItem(value: v, child: Text('$v seconds')),
                )
                .toList(),
            onChanged: (v) => setState(() => timeout = v ?? timeout),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Save agent')),
          if (widget.existing != null)
            TextButton(
              onPressed: () {
                context.read<SubAgentsBloc>().add(
                  DeleteSubAgent(widget.existing!.id),
                );
                Navigator.pop(context);
              },
              child: const Text('Delete agent'),
            ),
        ],
      ),
    ),
  );
  void _save() {
    if (name.text.trim().isEmpty ||
        description.text.trim().isEmpty ||
        instructions.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete all required fields.')),
      );
      return;
    }
    final old = widget.existing;
    final now = DateTime.now().toUtc();
    final agent = SubAgentDefinition(
      id: old?.id ?? const Uuid().v4(),
      name: name.text.trim(),
      description: description.text.trim(),
      instructions: instructions.text.trim(),
      llmMode: llmMode,
      llmProfileId: old?.llmProfileId,
      version: old?.version ?? '1.0.0',
      requiredConnectorIds: old?.requiredConnectorIds ?? const [],
      optionalConnectorIds: old?.optionalConnectorIds ?? const [],
      builtinDependencies: old?.builtinDependencies ?? const [],
      marketplaceManaged: old?.marketplaceManaged ?? false,
      catalogId: old?.catalogId,
      capabilities: capabilities.toList(),
      mcpServerIds: mcpServerIds.toList(),
      memoryMode: memoryMode,
      maxIterations: maxIterations,
      timeoutSeconds: timeout,
      allowedActions: old?.allowedActions ?? const [],
      enabled: old?.enabled ?? true,
      createdAt: old?.createdAt ?? now,
      updatedAt: now,
    );
    context.read<SubAgentsBloc>().add(SaveSubAgent(agent));
    Navigator.pop(context);
  }
}
