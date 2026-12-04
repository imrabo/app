import 'package:flutter/material.dart';
import 'package:imrabo/core/widgets/help_app_bar_action.dart';
import 'package:imrabo/routes.dart';

class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Marketplace'),
      actions: const [HelpAppBarAction()],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Extend your ImRabo workspace',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text(
          'Connect external tools or install specialist agents. Each item has a detail and dependency review before installation.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.extension_outlined)),
            title: const Text('Connectors'),
            subtitle: const Text(
              'MCP, direct API and built-in connector definitions.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.connectorCatalog),
          ),
        ),
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.smart_toy_outlined)),
            title: const Text('Sub-Agents'),
            subtitle: const Text(
              'Install declarative specialist agents into your local agent library.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.subAgentMarketplace),
          ),
        ),
      ],
    ),
  );
}
