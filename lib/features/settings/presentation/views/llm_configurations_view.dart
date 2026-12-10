// ignore_for_file: use_build_context_synchronously, deprecated_member_use

import 'package:flutter/material.dart';
import 'package:imrabo/core/theme/app_icons.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/core/storage/database.dart';
import 'package:imrabo/features/settings/data/datasources/llm_config_local_data_source.dart';
import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';
import 'package:imrabo/features/settings/domain/repositories/settings_repository.dart';
import 'package:imrabo/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:imrabo/features/settings/presentation/bloc/settings_event.dart';

class LlmConfigurationsView extends StatefulWidget {
  const LlmConfigurationsView({super.key});

  @override
  State<LlmConfigurationsView> createState() => _LlmConfigurationsViewState();
}

class _LlmConfigurationsViewState extends State<LlmConfigurationsView> {
  late final LlmConfigLocalDataSource _source;
  late Future<List<Map<String, Object?>>> _configs;

  @override
  void initState() {
    super.initState();
    _source = LlmConfigLocalDataSource(
      database: locator<AppDatabase>(),
      secureStorage: locator<SecureStorageService>(),
    );
    _configs = _loadConfigs();
  }

  Future<List<Map<String, Object?>>> _loadConfigs() async {
    var configs = await _source.getConfigs();

    // Always expose the pre-profile AI Provider configuration in this list,
    // even when the user has already created additional profiles. This keeps
    // existing installations compatible without overwriting the chosen profile.
    final hasLegacyProfile = configs.any(
      (config) => config['id'] == 'legacy-default',
    );
    if (!hasLegacyProfile) {
      final legacySettings = await locator<SettingsRepository>()
          .getLlmSettings();
      final legacyModel = legacySettings.llmModel?.trim() ?? '';
      if (legacyModel.isNotEmpty) {
        final legacyApiKey = await locator<SecureStorageService>().read(
          key: 'llm_api_key',
        );
        await _source.saveConfig(
          id: 'legacy-default',
          name: 'Current provider configuration',
          provider: legacySettings.llmProvider.name,
          baseUrl: legacySettings.llmBaseUrl ?? '',
          model: legacyModel,
          apiKey: legacyApiKey,
        );

        // Make the legacy profile active only when no saved profile is active.
        final hasActiveProfile = configs.any(
          (config) => config['is_active'] == 1,
        );
        if (!hasActiveProfile) {
          await _source.activateConfig('legacy-default');
        }
        configs = await _source.getConfigs();
      }
    }

    return configs;
  }

  void _refresh() {
    setState(() => _configs = _loadConfigs());
  }

  Future<void> _create() async {
    final saved = await _showEditor();
    if (saved) _refresh();
  }

  Future<void> _edit(Map<String, Object?> config) async {
    final saved = await _showEditor(config: config);
    if (saved) _refresh();
  }

  Future<bool> _showEditor({Map<String, Object?>? config}) async {
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController(text: config?['name']?.toString() ?? '');
    final url = TextEditingController(
      text: config?['base_url']?.toString() ?? '',
    );
    final model = TextEditingController(
      text: config?['model']?.toString() ?? '',
    );
    final apiKey = TextEditingController();
    var provider = LlmProviderType.values.firstWhere(
      (value) => value.name == config?['provider'],
      orElse: () => LlmProviderType.openaiCompatible,
    );
    var obscureKey = true;
    var saved = false;

    try {
      saved =
          await showModalBottomSheet<bool>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            showDragHandle: true,
            builder: (sheetContext) => StatefulBuilder(
              builder: (context, setSheetState) => Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  8,
                  20,
                  MediaQuery.of(context).viewInsets.bottom + 20,
                ),
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          config == null
                              ? 'Add LLM configuration'
                              : 'Edit LLM configuration',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: name,
                          decoration: const InputDecoration(
                            labelText: 'Configuration name',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Enter a name.'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<LlmProviderType>(
                          value: provider,
                          decoration: const InputDecoration(
                            labelText: 'Provider',
                            border: OutlineInputBorder(),
                          ),
                          items: LlmProviderType.values
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(_providerLabel(item)),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setSheetState(() => provider = value);
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: url,
                          keyboardType: TextInputType.url,
                          decoration: const InputDecoration(
                            labelText: 'Base URL',
                            hintText: 'https://api.example.com/v1',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            final raw = value?.trim() ?? '';
                            // A blank URL is valid for providers with a built-in
                            // endpoint; AgentRuntime supplies the provider default.
                            if (raw.isEmpty) return null;
                            final endpoint = Uri.tryParse(raw);
                            if (endpoint == null ||
                                !endpoint.hasAuthority ||
                                endpoint.host.isEmpty ||
                                !{'http', 'https'}.contains(endpoint.scheme) ||
                                endpoint.userInfo.isNotEmpty) {
                              return 'Enter a valid absolute HTTP(S) base URL.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: model,
                          decoration: const InputDecoration(
                            labelText: 'Model',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) =>
                              value == null || value.trim().isEmpty
                              ? 'Enter a model name.'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: apiKey,
                          obscureText: obscureKey,
                          decoration: InputDecoration(
                            labelText: 'API key',
                            hintText: config == null
                                ? 'Optional; stored securely'
                                : 'Leave blank to keep the saved key',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setSheetState(() => obscureKey = !obscureKey),
                              icon: Icon(
                                obscureKey
                                    ? AppIcons.visibility
                                    : AppIcons.visibilityOff,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () =>
                                    Navigator.pop(sheetContext, false),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton(
                                onPressed: () async {
                                  if (!formKey.currentState!.validate()) return;
                                  final id =
                                      config?['id']?.toString() ??
                                      DateTime.now().microsecondsSinceEpoch
                                          .toString();
                                  try {
                                    await _source.saveConfig(
                                      id: id,
                                      name: name.text,
                                      provider: provider.name,
                                      baseUrl: url.text,
                                      model: model.text,
                                      apiKey: apiKey.text,
                                    );
                                    if (sheetContext.mounted) {
                                      Navigator.pop(sheetContext, true);
                                    }
                                  } catch (error) {
                                    ScaffoldMessenger.of(
                                      sheetContext,
                                    ).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Could not save configuration: $error',
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: const Text('Save'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ) ??
          false;
    } finally {
      name.dispose();
      url.dispose();
      model.dispose();
      apiKey.dispose();
    }
    return saved;
  }

  Future<void> _activate(Map<String, Object?> config) async {
    try {
      await _source.activateConfig(config['id'].toString());
      if (!mounted) return;
      locator<SettingsBloc>().add(const LoadSettings());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${config['name']} is now the active model configuration.',
          ),
        ),
      );
      _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not activate configuration: $error')),
      );
    }
  }

  Future<void> _delete(Map<String, Object?> config) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete configuration?'),
        content: Text('Delete "${config['name']}" from this device?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (approved != true) return;
    try {
      await _source.deleteConfig(config['id'].toString());
      _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete configuration: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('LLM configurations')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _create,
        icon: const Icon(AppIcons.add),
        label: const Text('Add configuration'),
      ),
      body: FutureBuilder<List<Map<String, Object?>>>(
        future: _configs,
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
                    const Icon(AppIcons.errorOutline, size: 36),
                    const SizedBox(height: 12),
                    Text(
                      'Unable to load local configurations: ${snapshot.error}',
                    ),
                    TextButton(onPressed: _refresh, child: const Text('Retry')),
                  ],
                ),
              ),
            );
          }
          final configs = snapshot.data ?? const [];
          if (configs.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(AppIcons.tuneRounded, size: 48),
                    const SizedBox(height: 12),
                    Text(
                      'No saved configurations',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Your existing AI Provider settings remain available. Save additional provider and model profiles here.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _create,
                      icon: const Icon(AppIcons.add),
                      label: const Text('Add configuration'),
                    ),
                  ],
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => _refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: configs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = configs[index];
                final active = item['is_active'] == 1;
                final provider = LlmProviderType.values.firstWhere(
                  (value) => value.name == item['provider'],
                  orElse: () => LlmProviderType.openaiCompatible,
                );
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item['name'].toString(),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            if (active) const Chip(label: Text('Active')),
                            PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') _edit(item);
                                if (value == 'delete') _delete(item);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text('${_providerLabel(provider)} · ${item['model']}'),
                        Text(
                          item['base_url']?.toString() ?? 'No base URL',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            onPressed: active ? null : () => _activate(item),
                            icon: const Icon(AppIcons.checkCircleOutline),
                            label: Text(
                              active
                                  ? 'Currently active'
                                  : 'Use this configuration',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _providerLabel(LlmProviderType provider) => switch (provider) {
    LlmProviderType.openai => 'OpenAI',
    LlmProviderType.lmStudio => 'LM Studio',
    LlmProviderType.openaiCompatible => 'OpenAI Compatible',
  };
}
