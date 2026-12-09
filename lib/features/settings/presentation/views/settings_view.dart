import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:imrabo/core/widgets/help_app_bar_action.dart';
import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';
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

  @override
  Widget build(BuildContext context) {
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
              child: Text(state.errorMessage ?? 'Settings are unavailable.'),
            );
          }

          final settings = state.settings!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const _SectionTitle(title: 'Appearance'),
              Card(
                child: ListTile(
                  title: const Text('Theme'),
                  subtitle: Text(settings.themeMode.name),
                  trailing: DropdownButton<ThemeModeType>(
                    value: settings.themeMode,
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }

                      final updated = settings.copyWith(themeMode: value);

                      context.read<SettingsBloc>().add(UpdateSettings(updated));
                    },
                    items: ThemeModeType.values
                        .map(
                          (mode) => DropdownMenuItem(
                            value: mode,
                            child: Text(mode.name),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle(title: 'LLM'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Provider'),
                      trailing: DropdownButton<LlmProviderType>(
                        value: settings.llmProvider,
                        onChanged: (value) {
                          if (value == null) {
                            return;
                          }

                          final updated = settings.copyWith(llmProvider: value);

                          context.read<SettingsBloc>().add(
                            UpdateLlmSettings(updated),
                          );
                        },
                        items: LlmProviderType.values
                            .map(
                              (provider) => DropdownMenuItem(
                                value: provider,
                                child: Text(provider.name),
                              ),
                            )
                            .toList(),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Base URL'),
                      subtitle: Text(settings.llmBaseUrl ?? 'Not configured'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Model'),
                      subtitle: Text(settings.llmModel ?? 'Not configured'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const _SectionTitle(title: 'Local data'),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.folder_managed_outlined),
                  title: const Text('Local data & workspace'),
                  subtitle: const Text('View files, storage locations and change the workspace folder.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).pushNamed(AppRoutes.localData),
                ),
              ),
              const SizedBox(height: 16),
              const _SectionTitle(title: 'Application'),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Memory'),
                      value: settings.enableMemory,
                      onChanged: (value) {
                        final updated = settings.copyWith(enableMemory: value);

                        context.read<SettingsBloc>().add(
                          UpdateSettings(updated),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Notifications'),
                      value: settings.enableNotifications,
                      onChanged: (value) {
                        final updated = settings.copyWith(
                          enableNotifications: value,
                        );

                        context.read<SettingsBloc>().add(
                          UpdateSettings(updated),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const _SectionTitle(title: 'Assistant'),
              const FloatingAssistantCard(),
              const SizedBox(height: 24),

              const _SectionTitle(title: 'AI'),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.auto_awesome_rounded),
                  title: const Text('AI Provider'),
                  subtitle: Text(
                    '${settings.llmProvider.name}'
                    ' • '
                    '${settings.llmModel ?? 'No model configured'}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).pushNamed(AppRoutes.aiProvider);
                  },
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.storage_rounded),
                  title: const Text('Saved LLM configurations'),
                  subtitle: const Text(
                    'Manage local provider and model profiles.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.llmConfigurations),
                ),
              ),
              const SizedBox(height: 16),
              const _SectionTitle(title: 'App updates'),
              const AppUpdateCard(),
              const SizedBox(height: 16),
              const _SectionTitle(title: 'Marketplace'),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: const Text('Browse marketplace'),
                  subtitle: const Text(
                    'Discover connectors and specialist sub-agents.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.marketplace),
                ),
              ),
              const SizedBox(height: 16),
              const _SectionTitle(title: 'Tools & integrations'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.build_outlined),
                      title: const Text('Tools'),
                      subtitle: const Text(
                        'View built-in and connected MCP tools.',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).pushNamed(AppRoutes.tools);
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.hub_outlined),
                      title: const Text('MCP connections'),
                      subtitle: const Text(
                        'Manage remote Streamable HTTP servers.',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.of(context).pushNamed(AppRoutes.mcpServers);
                      },
                    ),
                  ],
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.smart_toy_outlined),
                  title: const Text('Sub-Agents'),
                  subtitle: const Text(
                    'Create and manage specialist agents available to the Main Agent.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.subAgents),
                ),
              ),
              const SizedBox(height: 16),
              const _SectionTitle(title: 'Configuration'),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: const Text('Configuration center'),
                  subtitle: const Text(
                    'Manage execution policies and all externally configured capabilities.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.configurationCenter),
                ),
              ),
              const SizedBox(height: 16),
              const _SectionTitle(title: 'Support'),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.feedback_outlined),
                  title: const Text('Help & feedback'),
                  subtitle: const Text('Contact support by email.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () =>
                      Navigator.of(context).pushNamed(AppRoutes.helpFeedback),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
