import 'package:flutter/material.dart';
import 'package:imrabo/core/theme/app_icons.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/features/connectors/runtime/connector_install_service.dart';
import 'package:imrabo/features/mcp/data/models/connector_catalog_entry.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_bloc.dart';
import 'package:imrabo/features/tools/presentation/bloc/tools_event.dart';
import 'package:url_launcher/url_launcher.dart';

import 'connector_configuration_screen.dart';

class ConnectorDetailScreen extends StatefulWidget {
  final ConnectorCatalogEntry entry;
  final ConnectorManifest manifest;
  final ConnectorInstallService installService;
  const ConnectorDetailScreen({
    super.key,
    required this.entry,
    required this.manifest,
    required this.installService,
  });
  @override
  State<ConnectorDetailScreen> createState() => _ConnectorDetailScreenState();
}

class _ConnectorDetailScreenState extends State<ConnectorDetailScreen> {
  late Future<InstalledConnector?> _installed;
  bool _working = false;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() =>
      _installed = widget.installService.findInstalled(widget.manifest.id);
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.manifest.name)),
    body: FutureBuilder<InstalledConnector?>(
      future: _installed,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final installed = snapshot.data;
        final manifest = widget.manifest;
        final fields = widget.installService.credentialFields(manifest);
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(label: Text(manifest.connectorType.toUpperCase())),
                Chip(label: Text('v${manifest.version}')),
                if (installed != null)
                  Chip(
                    label: Text(installed.enabled ? 'Installed' : 'Disabled'),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              manifest.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            Text(
              'Connection details',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            _info('Execution type', manifest.connectorType),
            _info('Authentication', manifest.authType),
            if (manifest.connectorType == 'mcp')
              _info('Endpoint', manifest.endpoint)
            else if (manifest.connection['baseUrl'] != null)
              _info('Base URL', manifest.connection['baseUrl'].toString()),
            if (manifest.documentation != null &&
                manifest.documentation!.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Documentation',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(AppIcons.menuBookOutlined),
                title: const Text('Open connector documentation'),
                subtitle: SelectableText(manifest.documentation!),
                trailing: const Icon(AppIcons.openInNew),
                onTap: () => _openDocumentation(manifest.documentation!),
              ),
            ],
            if (manifest.permissions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Permissions and access',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Text(
                'Review what this connector may access or do before installing.',
              ),
              ...manifest.permissions.map(
                (permission) => Card(
                  child: ListTile(
                    leading: Icon(
                      _permissionIcon(
                        permission['risk']?.toString() ?? 'other',
                      ),
                    ),
                    title: Text(permission['id']?.toString() ?? 'Permission'),
                    subtitle: Text(permission['description']?.toString() ?? ''),
                    trailing: Text(
                      permission['required'] == true ? 'Required' : 'Optional',
                    ),
                  ),
                ),
              ),
            ],
            if (fields.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Required configuration',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ...fields.map(
                (f) => _info(
                  f['label']?.toString() ?? f['key'].toString(),
                  f['required'] == true ? 'Required' : 'Optional',
                ),
              ),
            ],
            if (manifest.tools.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Tools exposed',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              ...manifest.tools.map(
                (tool) => Card(
                  child: ListTile(
                    leading: const Icon(AppIcons.buildCircleOutlined),
                    title: Text(tool['name']?.toString() ?? 'Tool'),
                    subtitle: Text(tool['description']?.toString() ?? ''),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            if (installed == null)
              FilledButton.icon(
                onPressed: _working ? null : _configureAndInstall,
                icon: const Icon(AppIcons.downloadOutlined),
                label: const Text('Install connector'),
              )
            else ...[
              SwitchListTile(
                title: const Text('Enabled'),
                value: installed.enabled,
                onChanged: _working ? null : _toggle,
              ),
              OutlinedButton.icon(
                onPressed: _working ? null : _configureAndUpdate,
                icon: const Icon(AppIcons.sync),
                label: Text(
                  installed.version != manifest.version
                      ? 'Update to v${manifest.version}'
                      : 'Reconfigure credentials',
                ),
              ),
              TextButton.icon(
                onPressed: _working ? null : _uninstall,
                icon: const Icon(AppIcons.deleteOutline),
                label: const Text('Uninstall connector'),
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
  Widget _info(String label, String value) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: SelectableText(value),
  );
  IconData _permissionIcon(String risk) => switch (risk) {
    'read' => AppIcons.visibilityOutlined,
    'write' => AppIcons.editOutlined,
    'network' => AppIcons.public,
    'location' => AppIcons.locationOnOutlined,
    'microphone' => AppIcons.micNone,
    'files' => AppIcons.folderOpenOutlined,
    'notifications' => AppIcons.notificationsNone,
    'other' => AppIcons.shieldOutlined,
    _ => AppIcons.shieldOutlined,
  };
  Future<void> _openDocumentation(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Documentation URL is invalid.')),
      );
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open documentation.')),
      );
    }
  }

  Future<bool> _confirmPermissionDisclosure() async {
    final permissions = widget.manifest.permissions;
    if (permissions.isEmpty) return true;
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Review connector permissions'),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Installing this connector makes the following access and actions available to the agent.',
                    ),
                    const SizedBox(height: 12),
                    ...permissions.map(
                      (p) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${p['id'] ?? 'Permission'} · ${p['risk'] ?? 'other'}',
                              style: Theme.of(ctx).textTheme.titleSmall,
                            ),
                            Text(p['description']?.toString() ?? ''),
                            Text(
                              p['required'] == true ? 'Required' : 'Optional',
                              style: Theme.of(ctx).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('I understand, continue'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<Map<String, String>?> _requestCredentials() async {
    final fields = widget.installService.credentialFields(widget.manifest);
    if (fields.isEmpty) return <String, String>{};
    return Navigator.of(context).push<Map<String, String>>(
      MaterialPageRoute(
        builder: (_) => ConnectorConfigurationScreen(
          connectorName: widget.manifest.name,
          fields: fields,
        ),
      ),
    );
  }

  Future<void> _configureAndInstall() async {
    if (!await _confirmPermissionDisclosure() || !mounted) return;
    final values = await _requestCredentials();
    if (values == null || !mounted) return;
    setState(() => _working = true);
    try {
      await widget.installService.install(widget.manifest, values);
      locator<ToolsBloc>().add(const ToolsRefreshed());
      if (mounted) {
        setState(_reload);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Connector installed.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Installation failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _configureAndUpdate() async {
    if (!await _confirmPermissionDisclosure() || !mounted) return;
    final values = await _requestCredentials();
    if (values == null || !mounted) return;
    setState(() => _working = true);
    try {
      await widget.installService.uninstall(widget.manifest.id);
      await widget.installService.install(widget.manifest, values);
      locator<ToolsBloc>().add(const ToolsRefreshed());
      if (mounted) {
        setState(_reload);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Connector updated.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Update failed: $e')));
      }
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  Future<void> _toggle(bool enabled) async {
    setState(() => _working = true);
    try {
      await widget.installService.setEnabled(widget.manifest.id, enabled);
      locator<ToolsBloc>().add(const ToolsRefreshed());
      if (mounted) setState(_reload);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not update connector: $e')),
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
        title: const Text('Uninstall connector?'),
        content: Text(
          'Remove ${widget.manifest.name} and its saved credentials?',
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
      await widget.installService.uninstall(widget.manifest.id);
      locator<ToolsBloc>().add(const ToolsRefreshed());
      if (mounted) {
        setState(_reload);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Connector uninstalled.')));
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
