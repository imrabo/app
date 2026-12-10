import 'package:flutter/material.dart';
import 'package:imrabo/core/theme/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/llm/llm_client_resolver.dart';
import 'package:imrabo/core/llm/llm_configuration.dart';
import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';
import 'package:imrabo/features/settings/domain/entities/settings.dart';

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

  LlmProviderType? _selectedProvider;
  bool _controllersInitialized = false;
  bool _obscureApiKey = true;
  bool _clearSavedApiKey = false;
  bool _saving = false;
  bool _testing = false;
  String? _connectionMessage;
  bool? _connectionSucceeded;

  @override
  void initState() {
    super.initState();

    final settings = context.read<SettingsBloc>().state.settings;

    _baseUrlController = TextEditingController(
      text: settings?.llmBaseUrl ?? '',
    );

    _modelController = TextEditingController(text: settings?.llmModel ?? '');

    _apiKeyController = TextEditingController();
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    _modelController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final state = context.read<SettingsBloc>().state;
    final settings = state.settings;

    if (settings == null) {
      return;
    }

    final baseUrl = _baseUrlController.text.trim();
    final model = _modelController.text.trim();
    final updated = settings.copyWith(
      llmProvider: _selectedProvider ?? settings.llmProvider,
      llmBaseUrl: baseUrl.isEmpty ? null : baseUrl,
      clearLlmBaseUrl: baseUrl.isEmpty,
      llmModel: model.isEmpty ? null : model,
      clearLlmModel: model.isEmpty,
    );

    try {
      final apiKey = _apiKeyController.text.trim();
      final secureStorage = locator<SecureStorageService>();
      if (apiKey.isNotEmpty) {
        await secureStorage.write(key: 'llm_api_key', value: apiKey);
      } else if (_clearSavedApiKey) {
        await secureStorage.delete(key: 'llm_api_key');
      }

      if (!mounted) return;
      setState(() {
        _saving = true;
      });
      context.read<SettingsBloc>().add(UpdateLlmSettings(updated));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save provider credentials: $error')),
      );
    }
  }

  Future<void> _testConnection(Settings settings) async {
    final provider = _selectedProvider ?? settings.llmProvider;
    final configuredBaseUrl = _baseUrlController.text.trim();
    final baseUrl = configuredBaseUrl.isEmpty
        ? _defaultBaseUrl(provider) ?? ''
        : configuredBaseUrl;
    final enteredApiKey = _apiKeyController.text.trim();

    setState(() {
      _testing = true;
      _connectionMessage = null;
      _connectionSucceeded = null;
    });

    try {
      final apiKey = enteredApiKey.isNotEmpty
          ? enteredApiKey
          : _clearSavedApiKey
          ? null
          : await locator<SecureStorageService>().read(key: 'llm_api_key');
      final client = locator<LlmClientResolver>().resolve(
        LlmConfiguration(
          provider: provider,
          baseUrl: baseUrl,
          model: _modelController.text.trim(),
          apiKey: apiKey,
        ),
      );
      await client.testConnection();
      if (!mounted) return;
      setState(() {
        _connectionMessage = 'Connection successful.';
        _connectionSucceeded = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _connectionMessage = 'Connection failed: $error';
        _connectionSucceeded = false;
      });
    } finally {
      if (mounted) {
        setState(() {
          _testing = false;
        });
      }
    }
  }

  String? _defaultBaseUrl(LlmProviderType provider) {
    return switch (provider) {
      LlmProviderType.openai => 'https://api.openai.com/v1',
      LlmProviderType.lmStudio => 'http://10.0.2.2:1234/v1',
      LlmProviderType.openaiCompatible => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Provider'),
        actions: [TextButton(onPressed: _save, child: const Text('Save'))],
      ),
      body: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (!_saving) return;
          if (state.status == SettingsStatus.loaded) {
            _saving = false;
            Navigator.of(context).pop();
          } else if (state.status == SettingsStatus.failure) {
            _saving = false;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'Unable to save settings.'),
              ),
            );
          }
        },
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
          if (!_controllersInitialized) {
            _baseUrlController.text = settings.llmBaseUrl ?? '';
            _modelController.text = settings.llmModel ?? '';
            _selectedProvider = settings.llmProvider;
            _controllersInitialized = true;
            if (_baseUrlController.text.trim().isEmpty) {
              _baseUrlController.text =
                  _defaultBaseUrl(settings.llmProvider) ?? '';
            }
          }
          final provider = _selectedProvider ?? settings.llmProvider;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const _SectionTitle(title: 'Provider'),
              Card(
                child: ListTile(
                  leading: const Icon(AppIcons.autoAwesomeRounded),
                  title: const Text('AI Provider'),
                  subtitle: Text(_providerLabel(provider)),
                  trailing: DropdownButton<LlmProviderType>(
                    value: provider,
                    underline: const SizedBox.shrink(),
                    onChanged: (value) {
                      if (value == null) {
                        return;
                      }

                      final previous = provider;
                      final currentUrl = _baseUrlController.text.trim();
                      final previousDefault = _defaultBaseUrl(previous);
                      setState(() {
                        _selectedProvider = value;
                        if (currentUrl.isEmpty ||
                            currentUrl == previousDefault) {
                          _baseUrlController.text =
                              _defaultBaseUrl(value) ?? '';
                        }
                        _connectionMessage = null;
                        _connectionSucceeded = null;
                      });
                    },
                    items: LlmProviderType.values
                        .map(
                          (provider) => DropdownMenuItem(
                            value: provider,
                            child: Text(_providerLabel(provider)),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const _SectionTitle(title: 'Connection'),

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
                          prefixIcon: Icon(AppIcons.linkRounded),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: _modelController,
                        decoration: const InputDecoration(
                          labelText: 'Model',
                          hintText: 'Model name',
                          prefixIcon: Icon(AppIcons.memoryRounded),
                          border: OutlineInputBorder(),
                        ),
                      ),

                      const SizedBox(height: 16),

                      TextField(
                        controller: _apiKeyController,
                        obscureText: _obscureApiKey,
                        decoration: InputDecoration(
                          labelText: 'API Key',
                          hintText: 'Leave blank to keep the saved key',
                          prefixIcon: const Icon(AppIcons.keyRounded),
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
                                  ? AppIcons.visibilityOutlined
                                  : AppIcons.visibilityOffOutlined,
                            ),
                          ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () {
                            setState(() {
                              _apiKeyController.clear();
                              _clearSavedApiKey = true;
                            });
                          },
                          icon: const Icon(AppIcons.deleteOutlineRounded),
                          label: const Text('Remove saved API key'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const _SectionTitle(title: 'Connection Test'),

              Card(
                child: ListTile(
                  leading: const Icon(AppIcons.networkCheckRounded),
                  title: const Text('Test connection'),
                  subtitle: const Text(
                    'Verify that ImRabo can connect to this provider.',
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: _testing
                        ? null
                        : () => _testConnection(settings),
                    child: _testing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Test'),
                  ),
                ),
              ),
              if (_connectionMessage case final message?)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    message,
                    style: TextStyle(
                      color: _connectionSucceeded == true
                          ? Theme.of(context).colorScheme.tertiary
                          : Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              _ProviderHint(provider: provider),
            ],
          );
        },
      ),
    );
  }

  String _providerLabel(LlmProviderType provider) {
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

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ProviderHint extends StatelessWidget {
  final LlmProviderType provider;

  const _ProviderHint({required this.provider});

  @override
  Widget build(BuildContext context) {
    String title;
    String description;

    if (provider == LlmProviderType.lmStudio) {
      title = 'LM Studio';
      description =
          'For an Android emulator connecting to LM Studio running on '
          'your development machine, use http://10.0.2.2:1234/v1.';
    } else if (provider == LlmProviderType.openai) {
      title = 'OpenAI';
      description = 'Use your OpenAI API endpoint and provide an API key.';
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
            const Icon(AppIcons.infoOutlineRounded),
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
