import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';

import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';

class AiProviderView extends StatefulWidget {
  const AiProviderView({super.key});

  @override
  State<AiProviderView> createState() => _AiProviderViewState();
}

class _AiProviderViewState extends State<AiProviderView> {
  late final TextEditingController _baseUrlController;
  late final TextEditingController _modelController;
  late final TextEditingController _apiKeyController;

  bool _obscureApiKey = true;

  @override
  void initState() {
    super.initState();

    final settings = context.read<SettingsBloc>().state.settings;

    _baseUrlController = TextEditingController(
      text: settings?.llmBaseUrl ?? '',
    );

    _modelController = TextEditingController(
      text: settings?.llmModel ?? '',
    );

    _apiKeyController = TextEditingController();
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _modelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  void _save() {
    final state = context.read<SettingsBloc>().state;
    final settings = state.settings;

    if (settings == null) {
      return;
    }

    final updated = settings.copyWith(
      llmBaseUrl: _baseUrlController.text.trim().isEmpty
          ? null
          : _baseUrlController.text.trim(),
      llmModel: _modelController.text.trim().isEmpty
          ? null
          : _modelController.text.trim(),
    );

    context.read<SettingsBloc>().add(
      UpdateLlmSettings(updated),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Provider'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: BlocBuilder<SettingsBloc, SettingsState>(
        builder: (context, state) {
          if (state.status == SettingsStatus.loading ||
              state.status == SettingsStatus.initial) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.settings == null) {
            return Center(
              child: Text(
                state.errorMessage ?? 'Settings are unavailable.',
              ),
            );
          }

          final settings = state.settings!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const _SectionTitle(
                title: 'Provider',
              ),
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.auto_awesome_rounded,
                  ),
                  title: const Text('AI Provider'),
                  subtitle: Text(
                    _providerLabel(settings.llmProvider),
                  ),
                  trailing: DropdownButton<LlmProviderType>(
                    value: settings.llmProvider,
                    underline: const SizedBox.shrink(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }

                      final updated = settings.copyWith(
                        llmProvider: value,
                      );

                      context.read<SettingsBloc>().add(
                        UpdateLlmSettings(updated),
                      );

                      _applyProviderDefaults(value);
                    },
                    items: LlmProviderType.values
                        .map(
                          (provider) => DropdownMenuItem(
                            value: provider,
                            child: Text(
                              _providerLabel(provider),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const _SectionTitle(
                title: 'Connection',
              ),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _baseUrlController,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          labelText: 'Base URL',
                          hintText: 'https://api.example.com/v1',
                          prefixIcon: Icon(
                            Icons.link_rounded,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: _modelController,
                        decoration: const InputDecoration(
                          labelText: 'Model',
                          hintText: 'Model name',
                          prefixIcon: Icon(
                            Icons.memory_rounded,
                          ),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: _apiKeyController,
                        obscureText: _obscureApiKey,
                        decoration: InputDecoration(
                          labelText: 'API Key',
                          hintText: 'Optional',
                          prefixIcon: const Icon(
                            Icons.key_rounded,
                          ),
                          suffixIcon: IconButton(
                            tooltip: _obscureApiKey
                                ? 'Show API key'
                                : 'Hide API key',
                            onPressed: () {
                              setState(() {
                                _obscureApiKey = !_obscureApiKey;
                              });
                            },
                            icon: Icon(
                              _obscureApiKey
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const _SectionTitle(
                title: 'Connection Test',
              ),

              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.network_check_rounded,
                  ),
                  title: const Text(
                    'Test connection',
                  ),
                  subtitle: const Text(
                    'Verify that ImRabo can connect to this provider.',
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: () {
                      // Add TestConnection event here.
                    },
                    child: const Text('Test'),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _ProviderHint(
                provider: settings.llmProvider,
              ),
            ],
          );
        },
      ),
    );
  }

  void _applyProviderDefaults(
    LlmProviderType provider,
  ) {
    final providerName = provider.name.toLowerCase();

    if (providerName.contains('lm')) {
      _baseUrlController.text = 'http://10.0.2.2:1234/v1';
    }

    if (providerName.contains('openai')) {
      _baseUrlController.text = 'https://api.openai.com/v1';
    }
  }

  String _providerLabel(
    LlmProviderType provider,
  ) {
    switch (provider.name.toLowerCase()) {
      case 'lmstudio':
      case 'lm_studio':
      case 'lm studio':
        return 'LM Studio';

      case 'openai':
        return 'OpenAI';

      case 'openai_compatible':
      case 'openaicompatible':
        return 'OpenAI Compatible';

      default:
        return provider.name;
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 4,
        bottom: 8,
      ),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _ProviderHint extends StatelessWidget {
  final LlmProviderType provider;

  const _ProviderHint({
    required this.provider,
  });

  @override
  Widget build(BuildContext context) {
    final name = provider.name.toLowerCase();

    String title;
    String description;

    if (name.contains('lm')) {
      title = 'LM Studio';
      description =
          'For an Android emulator connecting to LM Studio running on '
          'your development machine, use http://10.0.2.2:1234/v1.';
    } else if (name.contains('openai')) {
      title = 'OpenAI';
      description =
          'Use your OpenAI API endpoint and provide an API key.';
    } else {
      title = 'OpenAI Compatible';
      description =
          'Enter the base URL and model exposed by your compatible server.';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline_rounded,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}