import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/widgets/help_app_bar_action.dart';
import 'package:imrabo/features/activity/presentation/activity_screen.dart';
import 'package:imrabo/features/settings/data/enums/theme_mode_enum.dart';
import 'package:imrabo/features/settings/presentation/widgets/app_update_card.dart';
import 'package:imrabo/features/settings/presentation/widgets/floating_assistant_card.dart';
import 'package:imrabo/routes.dart';

import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(const LoadSettings());
  }

  void _open(String route) => Navigator.of(context).pushNamed(route);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: const [HelpAppBarAction()],
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state.status == SettingsStatus.loading ||
              state.status == SettingsStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.settings == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.settings_suggest_outlined, size: 40),
                    const SizedBox(height: 12),
                    Text(
                      state.errorMessage ?? 'Settings are unavailable.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonalIcon(
                      onPressed: () =>
                          context.read<SettingsBloc>().add(const LoadSettings()),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final settings = state.settings!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Text(
                'Configure your workspace by task. Everyday preferences stay here; detailed provider, agent, and connection controls open in their dedicated screens.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 22),
              _SettingsGroup(
                title: 'Your experience',
                description: 'Appearance and everyday app behavior.',
                children: [
                  ListTile(
                    leading: const Icon(Icons.palette_outlined),
                    title: const Text('Appearance'),
                    subtitle: Text('Theme · ${settings.themeMode.name}'),
                    trailing: DropdownButton<ThemeModeType>(
                      value: settings.themeMode,
                      underline: const SizedBox.shrink(),
                      onChanged: (value) {
                        if (value == null) return;
                        context.read<SettingsBloc>().add(
                          UpdateSettings(settings.copyWith(themeMode: value)),
                        );
                      },
                      items: ThemeModeType.values
                          .map((mode) => DropdownMenuItem(
                                value: mode,
                                child: Text(mode.name),
                              ))
                          .toList(),
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile(
                    secondary: const Icon(Icons.psychology_outlined),
                    title: const Text('Memory'),
                    subtitle: const Text('Allow the assistant to use saved context.'),
                    value: settings.enableMemory,
                    onChanged: (value) => context.read<SettingsBloc>().add(
                      UpdateSettings(settings.copyWith(enableMemory: value)),
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_outlined),
                    title: const Text('Notifications'),
                    subtitle: const Text('Receive app notifications.'),
                    value: settings.enableNotifications,
                    onChanged: (value) => context.read<SettingsBloc>().add(
                      UpdateSettings(
                        settings.copyWith(enableNotifications: value),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SettingsGroup(
                title: 'AI models',
                description: 'Choose providers and manage model profiles.',
                children: [
                  _SettingsDestination(
                    icon: Icons.auto_awesome_outlined,
                    title: 'AI provider',
                    subtitle: '${settings.llmProvider.name} · ${settings.llmModel ?? 'No model selected'}',
                    onTap: () => _open(AppRoutes.aiProvider),
                  ),
                  const Divider(height: 1, indent: 56),
                  _SettingsDestination(
                    icon: Icons.storage_outlined,
                    title: 'Saved model configurations',
                    subtitle: 'Create, test, activate, and manage provider profiles.',
                    onTap: () => _open(AppRoutes.llmConfigurations),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SettingsGroup(
                title: 'Assistants',
                description: 'Configure specialist agents and discover capabilities.',
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: FloatingAssistantCard(),
                  ),
                  const Divider(height: 1, indent: 56),
                  _SettingsDestination(
                    icon: Icons.smart_toy_outlined,
                    title: 'Manage assistants',
                    subtitle: 'Edit local agents, enable capabilities, and import or export definitions.',
                    onTap: () => _open(AppRoutes.subAgents),
                  ),
                  const Divider(height: 1, indent: 56),
                  _SettingsDestination(
                    icon: Icons.explore_outlined,
                    title: 'Discover assistants',
                    subtitle: 'Browse, inspect dependencies, and install specialist agents.',
                    onTap: () => _open(AppRoutes.subAgentMarketplace),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SettingsGroup(
                title: 'Connections and tools',
                description: 'Manage integrations and execution capabilities.',
                children: [
                  _SettingsDestination(
                    icon: Icons.hub_outlined,
                    title: 'MCP servers',
                    subtitle: 'Configure remote Streamable HTTP connections.',
                    onTap: () => _open(AppRoutes.mcpServers),
                  ),
                  const Divider(height: 1, indent: 56),
                  _SettingsDestination(
                    icon: Icons.extension_outlined,
                    title: 'Connector catalog',
                    subtitle: 'Browse available external integrations.',
                    onTap: () => _open(AppRoutes.connectorCatalog),
                  ),
                  const Divider(height: 1, indent: 56),
                  _SettingsDestination(
                    icon: Icons.build_outlined,
                    title: 'Tools',
                    subtitle: 'Inspect built-in and connected tools.',
                    onTap: () => _open(AppRoutes.tools),
                  ),
                  const Divider(height: 1, indent: 56),
                  _SettingsDestination(
                    icon: Icons.tune_outlined,
                    title: 'Advanced configuration',
                    subtitle: 'Execution policies and externally configured capabilities.',
                    onTap: () => _open(AppRoutes.configurationCenter),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SettingsGroup(
                title: 'Workspace and diagnostics',
                description: 'Manage local files and inspect application activity.',
                children: [
                  _SettingsDestination(
                    icon: Icons.folder_open_outlined,
                    title: 'Local storage',
                    subtitle: 'Review local files, storage locations, and workspace folder.',
                    onTap: () => _open(AppRoutes.localData),
                  ),
                  const Divider(height: 1, indent: 56),
                  _SettingsDestination(
                    icon: Icons.monitor_heart_outlined,
                    title: 'Activity and diagnostics',
                    subtitle: 'Inspect tool runs, errors, and configuration events.',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ActivityScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _SettingsGroup(
                title: 'App and support',
                description: 'Version updates and help.',
                children: [
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: AppUpdateCard(),
                  ),
                  const Divider(height: 1, indent: 56),
                  _SettingsDestination(
                    icon: Icons.storefront_outlined,
                    title: 'Marketplace',
                    subtitle: 'Browse available tools and specialist agents.',
                    onTap: () => _open(AppRoutes.marketplace),
                  ),
                  const Divider(height: 1, indent: 56),
                  _SettingsDestination(
                    icon: Icons.feedback_outlined,
                    title: 'Help and feedback',
                    subtitle: 'Contact support and share product feedback.',
                    onTap: () => _open(AppRoutes.helpFeedback),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  final String title;
  final String description;
  final List<Widget> children;

  const _SettingsGroup({
    required this.title,
    required this.description,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        Material(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingsDestination extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingsDestination({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minVerticalPadding: 12,
      leading: Icon(icon, size: 21),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
