import 'package:flutter/material.dart';

import 'package:imrabo/features/mcp/data/models/mcp_server.dart';

class McpServerCard extends StatelessWidget {
  final McpServerConfig server;

  /// Whether this server is currently being tested.
  final bool testing;

  /// Called when the enabled switch changes.
  final ValueChanged<bool>? onEnabledChanged;

  /// Called when the user wants to test the connection.
  final VoidCallback? onTestConnection;

  /// Called when the user wants to view/load tools.
  final VoidCallback? onTools;

  /// Called when the user wants to edit the server.
  final VoidCallback? onEdit;

  /// Called when the user wants to remove the server.
  final VoidCallback? onDelete;

  const McpServerCard({
    super.key,
    required this.server,
    this.testing = false,
    this.onEnabledChanged,
    this.onTestConnection,
    this.onTools,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            _buildServerInformation(context),
            const SizedBox(height: 12),
            _buildActions(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        _buildServerIcon(context),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                server.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  _StatusIndicator(enabled: server.enabled),
                  const SizedBox(width: 6),
                  Text(
                    server.enabled ? 'Enabled' : 'Disabled',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        Switch(value: server.enabled, onChanged: onEnabledChanged),
        _buildMenu(context),
      ],
    );
  }

  Widget _buildServerIcon(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.hub_outlined,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }

  Widget _buildServerInformation(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _InfoRow(icon: Icons.link, label: 'Endpoint', value: server.url),
          const SizedBox(height: 8),
          _InfoRow(
            icon: Icons.swap_horiz,
            label: 'Transport',
            value: _transportLabel(server.transport),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: testing ? null : onTestConnection,
            icon: testing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.network_check_outlined),
            label: Text(testing ? 'Testing...' : 'Test connection'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.icon(
            onPressed: server.enabled ? onTools : null,
            icon: const Icon(Icons.build_outlined),
            label: const Text('Tools'),
          ),
        ),
      ],
    );
  }

  PopupMenuButton<String> _buildMenu(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (action) {
        switch (action) {
          case 'edit':
            onEdit?.call();
            break;

          case 'delete':
            onDelete?.call();
            break;
        }
      },
      itemBuilder: (_) {
        return const [
          PopupMenuItem<String>(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_outlined),
                SizedBox(width: 12),
                Text('Edit'),
              ],
            ),
          ),
          PopupMenuItem<String>(
            value: 'delete',
            child: Row(
              children: [
                Icon(Icons.delete_outline),
                SizedBox(width: 12),
                Text('Remove'),
              ],
            ),
          ),
        ];
      },
    );
  }

  String _transportLabel(String transport) {
    switch (transport) {
      case 'streamableHttp':
        return 'Streamable HTTP';

      default:
        return transport;
    }
  }
}

class _StatusIndicator extends StatelessWidget {
  final bool enabled;

  const _StatusIndicator({required this.enabled});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: enabled ? Colors.green : Theme.of(context).colorScheme.outline,
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 18,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 72,
          child: Text(label, style: Theme.of(context).textTheme.labelMedium),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
