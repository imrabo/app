// ignore_for_file: avoid_dynamic_calls

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:imrabo/features/sub_agents/data/datasources/sub_agent_catalog_data_source.dart';
import 'package:imrabo/features/sub_agents/domain/services/sub_agent_marketplace_service.dart';
import 'package:url_launcher/url_launcher.dart';

class SubAgentMarketplaceDetailScreen extends StatefulWidget {
  final SubAgentCatalogManifest manifest;
  final SubAgentMarketplaceService service;
  const SubAgentMarketplaceDetailScreen({
    super.key,
    required this.manifest,
    required this.service,
  });
  @override
  State<SubAgentMarketplaceDetailScreen> createState() =>
      _SubAgentMarketplaceDetailScreenState();
}

class _SubAgentMarketplaceDetailScreenState
    extends State<SubAgentMarketplaceDetailScreen> {
  bool _working = false;
  late Future<_State> _state;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() => _state = _load();
  Future<_State> _load() async {
    final agent = widget.manifest.agent;
    final installed = await widget.service.getInstalled(agent.id);
    final dependencies = await widget.service.checkDependencies(agent);
    return _State(installed, dependencies);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.manifest.entry.name)),
    body: FutureBuilder<_State>(
      future: _state,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text(snapshot.error.toString()));
        }
        final value = snapshot.data!;
        final agent = widget.manifest.agent;
        final report = value.dependencies;
        final installed = value.installed;
        final canInstall = report.canInstall;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text(widget.manifest.entry.category)),
                Chip(label: Text('v${agent.version}')),
                if (installed != null)
                  Chip(
                    label: Text(installed.enabled ? 'Installed' : 'Disabled'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              agent.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            Text(
              'What this agent does',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SelectableText(agent.instructions),
            if (widget.manifest.documentationContent != null &&
                widget.manifest.documentationContent!.trim().isNotEmpty) ...[
              const SizedBox(height: 20),
              Text(
                'Documentation',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: MarkdownBody(
                    data: widget.manifest.documentationContent!,
                    selectable: true,
                    onTapLink: (text, href, title) {
                      final uri = href == null ? null : Uri.tryParse(href);
                      if (uri != null &&
                          uri.scheme == 'https' &&
                          uri.host.isNotEmpty) {
                        // External documentation links are opened from an explicit tap.
                        importUrlLauncher(uri);
                      }
                    },
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            Text(
              'Capabilities',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Wrap(
              spacing: 8,
              children: agent.capabilities
                  .map((e) => Chip(label: Text(e)))
                  .toList(),
            ),
            const SizedBox(height: 20),
            Text(
              'Requested actions and permissions',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (agent.allowedActions.isEmpty)
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.shield_outlined),
                title: Text('No additional actions requested'),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: agent.allowedActions
                    .map(
                      (action) => Chip(
                        avatar: const Icon(
                          Icons.verified_user_outlined,
                          size: 16,
                        ),
                        label: Text(action),
                      ),
                    )
                    .toList(),
              ),
            const SizedBox(height: 20),
            Text(
              'Dependencies',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (agent.requiredConnectorIds.isEmpty &&
                agent.optionalConnectorIds.isEmpty &&
                agent.builtinDependencies.isEmpty)
              const ListTile(
                leading: Icon(Icons.check_circle_outline),
                title: Text('No external dependencies'),
              )
            else ...[
              ...agent.requiredConnectorIds.map(
                (id) => _dependency(
                  'Required connector: $id',
                  !report.missingRequiredConnectors.contains(id),
                ),
              ),
              ...agent.optionalConnectorIds.map(
                (id) => _dependency(
                  'Optional connector: $id',
                  !report.missingOptionalConnectors.contains(id),
                ),
              ),
              ...agent.builtinDependencies.map(
                (name) => _dependency(
                  'Built-in tool: $name',
                  !report.missingBuiltinTools.contains(name),
                ),
              ),
            ],
            if (report.missingOptionalConnectors.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Optional integrations not installed: ${report.missingOptionalConnectors.join(', ')}. The agent can still be installed, but those capabilities will be unavailable.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            if (!canInstall)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Install is blocked until the required dependencies are installed and enabled.',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 24),
            if (installed == null)
              FilledButton.icon(
                onPressed: !canInstall || _working ? null : _install,
                icon: const Icon(Icons.download_outlined),
                label: const Text('Install sub-agent'),
              )
            else ...[
              SwitchListTile(
                title: const Text('Enabled'),
                value: installed.enabled,
                onChanged: _working ? null : _toggle,
              ),
              if (installed.version != agent.version)
                OutlinedButton.icon(
                  onPressed: _working ? null : _install,
                  icon: const Icon(Icons.system_update_alt),
                  label: Text('Update to v${agent.version}'),
                ),
              TextButton.icon(
                onPressed: _working ? null : _uninstall,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Uninstall'),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
              ),
            ],
            if (_working)
              const Padding(
                padding: EdgeInsets.all(12),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        );
      },
    ),
  );
  Widget _dependency(String label, bool available) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(
      available ? Icons.check_circle : Icons.error_outline,
      color: available ? Colors.green : Theme.of(context).colorScheme.error,
    ),
    title: Text(label),
    trailing: Text(available ? 'Ready' : 'Missing'),
  );
  Future<void> _install() async {
    setState(() => _working = true);
    try {
      await widget.service.install(widget.manifest);
      if (mounted) {
        setState(_reload);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Sub-agent installed.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not install sub-agent: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _toggle(bool enabled) async {
    setState(() => _working = true);
    try {
      await widget.service.setEnabled(widget.manifest.agent.id, enabled);
      if (mounted) setState(_reload);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not change sub-agent state: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _uninstall() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Uninstall sub-agent?'),
        content: Text(
          'Remove ${widget.manifest.entry.name} from your local library?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Uninstall'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _working = true);
    try {
      await widget.service.uninstall(widget.manifest.entry.id);
      if (mounted) {
        setState(_reload);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Sub-agent uninstalled.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Uninstall failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }
}

Future<bool> importUrlLauncher(Uri uri) async {
  // url_launcher is already used by the app's Help and update flows.
  return await launchUrl(uri, mode: LaunchMode.externalApplication);
}

class _State {
  final dynamic installed;
  final SubAgentDependencyReport dependencies;
  const _State(this.installed, this.dependencies);
}
