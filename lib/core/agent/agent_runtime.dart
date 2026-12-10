import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:imrabo/core/agent/agent_execution_settings.dart';
import 'package:imrabo/core/agent/agent_request.dart';
import 'package:imrabo/core/agent/agent_response.dart';
import 'package:imrabo/core/agent/sub_agent_registry.dart';
import 'package:imrabo/core/di/locator.dart';
import 'package:imrabo/core/llm/llm_client.dart';
import 'package:imrabo/core/llm/llm_client_resolver.dart';
import 'package:imrabo/core/llm/llm_configuration.dart';
import 'package:imrabo/core/llm/llm_message.dart';
import 'package:imrabo/core/services/activity/activity_local_data_source.dart';
import 'package:imrabo/core/services/permissions/permission_service.dart';
import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/core/storage/shared_pref.dart';
import 'package:imrabo/features/connectors/runtime/connector_install_service.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_client.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_local_data_source.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:imrabo/features/mcp/data/models/mcp_tool.dart';
import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';
import 'package:imrabo/features/settings/domain/repositories/settings_repository.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_executor.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class AgentRuntime {
  final LlmClientResolver llmClientResolver;
  final SettingsRepository settingsRepository;
  final SecureStorageService secureStorage;
  final PermissionService permissionService;
  final McpLocalDataSource mcpLocalDataSource;
  final Dio dio;
  final ToolRegistry toolRegistry;
  final ToolExecutor toolExecutor;
  final SubAgentRegistry subAgentRegistry;
  final ConnectorInstallService connectorInstallService;

  const AgentRuntime({
    required this.llmClientResolver,
    required this.settingsRepository,
    required this.secureStorage,
    required this.permissionService,
    required this.mcpLocalDataSource,
    required this.dio,
    required this.toolRegistry,
    required this.toolExecutor,
    required this.subAgentRegistry,
    required this.connectorInstallService,
  });

  Future<AgentResponse> run(AgentRequest request) async {
    // LLM configuration is required for chat.
    // MCP configuration and availability are optional.
    final settings = await settingsRepository.getLlmSettings();

    final apiKey = await secureStorage.read(key: 'llm_api_key');

    final configuredBaseUrl = settings.llmBaseUrl?.trim() ?? '';

    final baseUrl = configuredBaseUrl.isNotEmpty
        ? configuredBaseUrl
        : switch (settings.llmProvider) {
            LlmProviderType.openai => 'https://api.openai.com/v1',
            LlmProviderType.lmStudio => 'http://10.0.2.2:1234/v1',
            LlmProviderType.openaiCompatible => '',
          };

    final llmClient = llmClientResolver.resolve(
      LlmConfiguration(
        provider: settings.llmProvider,
        baseUrl: baseUrl,
        model: settings.llmModel ?? '',
        apiKey: apiKey,
      ),
    );

    // Always register built-in tools first.
    // Chat must work even when no MCP servers are available.
    final tools = <Tool>[...toolRegistry.all];

    final clients = <McpClient>[];
    final executions = <AgentToolExecution>[];

    final executionSettings = AgentExecutionSettings.decode(
      locator<SharedPref>().getString(AgentExecutionSettings.storageKey),
    );
    final isSubAgentRequest = request.metadata['sub_agent'] == true;
    final configuredTimeout =
        request.metadata['execution_timeout_seconds'] is int
        ? request.metadata['execution_timeout_seconds'] as int
        : (isSubAgentRequest
              ? executionSettings.subAgentTimeoutSeconds
              : executionSettings.mainTimeoutSeconds);
    final executionDeadline = request.metadata['execution_deadline'] is String
        ? request.metadata['execution_deadline'] as String
        : DateTime.now()
              .toUtc()
              .add(Duration(seconds: configuredTimeout))
              .toIso8601String();
    final executionRequest = AgentRequest(
      id: request.id,
      message: request.message,
      conversationId: request.conversationId,
      metadata: {...request.metadata, 'execution_deadline': executionDeadline},
    );

    try {
      // MCP loading must never prevent ordinary chat.
      final isSubAgent = request.metadata['sub_agent'] == true;
      final allowedMcpServers = isSubAgent
          ? (request.metadata['allowed_mcp_server_ids'] as List? ?? const [])
                .whereType<String>()
                .toSet()
          : null;
      await _loadMcpTools(
        tools: tools,
        clients: clients,
        allowedServerIds: allowedMcpServers,
      );

      if (isSubAgent) {
        final allowed =
            (request.metadata['allowed_tool_names'] as List? ?? const [])
                .whereType<String>()
                .toSet();
        tools.removeWhere((tool) => !allowed.contains(tool.name));
      } else {
        tools.add(_ListSubAgentsTool(subAgentRegistry));
        tools.add(
          _RunSubAgentTool(
            (arguments) => _runSubAgent(request, tools, arguments),
          ),
        );
      }

      final toolsByName = {for (final tool in tools) tool.name: tool};

      final messages = <LlmMessage>[
        LlmMessage.system(
          'You are ImRabo. You can discover specialist sub-agents with list_sub_agents and delegate a bounded task with run_sub_agent when specialization materially improves the result. Do not delegate simple requests. When the user asks to view a known location and you have reliable latitude and longitude, include a fenced osm_map block containing valid JSON with lat, lon, title, and optional description. Do not invent coordinates. For a useful external action, you may include a fenced imrabo_card block with valid JSON fields title, description, action_label, and an https URL. Do not output executable HTML or JavaScript.'
          "${request.metadata['system_instructions'] is String ? '\n\nSpecialist instructions:\n${request.metadata['system_instructions']}' : ''}"
          "${request.metadata['sub_agent'] == true ? '\nYou are a specialist sub-agent. Complete only the assigned task. Do not claim to be the main assistant. Do not delegate to other agents.' : ''}",
        ),
        LlmMessage(
          role: LlmMessageRole.user,
          content: await _buildUserContent(request),
        ),
      ];

      // Agent execution loop.
      final configuredTurns =
          request.metadata['execution_max_iterations'] is int
          ? (request.metadata['execution_max_iterations'] as int).clamp(1, 100)
          : (isSubAgentRequest
                ? executionSettings.subAgentMaxIterations
                : executionSettings.mainMaxIterations);
      var totalToolCalls = 0;
      String? lastAssistantContent;
      final seenToolCalls = <String>{};
      for (var turn = 0; turn < configuredTurns; turn++) {
        _ensureExecutionDeadline(executionRequest);
        final response = await llmClient.complete(
          LlmRequest(
            messages: messages,
            tools: tools
                .map(
                  (tool) => LlmTool(
                    name: tool.name,
                    description: tool.description,
                    inputSchema: tool.inputSchema,
                  ),
                )
                .toList(),
          ),
        );
        _ensureExecutionDeadline(executionRequest);
        lastAssistantContent = response.content;

        // No more tool calls: return the assistant response.
        if (!response.hasToolCalls) {
          return AgentResponse(
            content: response.content,
            requestId: request.id,
            executions: executions,
          );
        }

        messages.add(
          LlmMessage.assistant(
            response.content ?? '',
            toolCalls: response.toolCalls
                .map(
                  (call) => {
                    'id': call.id,
                    'type': 'function',
                    'function': {
                      'name': call.name,
                      'arguments': jsonEncode(call.arguments),
                    },
                  },
                )
                .toList(),
          ),
        );

        // Execute requested tools independently.
        for (final call in response.toolCalls) {
          _ensureExecutionDeadline(executionRequest);
          totalToolCalls++;
          if (totalToolCalls > executionSettings.maxToolCalls) {
            return AgentResponse(
              content: lastAssistantContent,
              requestId: request.id,
              executions: executions,
            );
          }
          final signature = '${call.name}:${jsonEncode(call.arguments)}';
          if (executionSettings.detectRepeatedToolCalls &&
              !seenToolCalls.add(signature)) {
            messages.add(
              LlmMessage.tool(
                content: jsonEncode({
                  'error':
                      'Repeated identical tool call blocked by execution policy.',
                }),
                toolCallId: call.id,
                toolName: call.name,
              ),
            );
            continue;
          }
          final startedAt = DateTime.now();
          final permissionError = await _ensureRequiredPermission(call.name);
          final result = permissionError == null
              ? await _executeTool(
                  callName: call.name,
                  arguments: call.arguments,
                  toolsByName: toolsByName,
                )
              : ToolResult.failure(permissionError);
          final toolCompletedAt = DateTime.now();
          executions.add(
            AgentToolExecution(
              capabilityId: call.name,
              arguments: call.arguments,
              result: result.data,
              success: result.success,
              error: result.error,
              startedAt: startedAt,
              completedAt: toolCompletedAt,
            ),
          );
          final conversationId = request.conversationId;
          if (conversationId != null && conversationId.isNotEmpty) {
            await locator<ActivityLocalDataSource>().record(
              conversationId: conversationId,
              requestId: request.id,
              type: 'tool',
              title: 'Tool ${call.name}',
              status: result.success ? 'success' : 'error',
              details: {
                'toolName': call.name,
                'arguments': call.arguments,
                'result': result.data,
                'error': result.error,
                'startedAt': startedAt.toIso8601String(),
                'completedAt': toolCompletedAt.toIso8601String(),
                'durationMs': toolCompletedAt
                    .difference(startedAt)
                    .inMilliseconds,
                'agentId': request.metadata['agent_id'],
                'agentName': request.metadata['agent_name'] ?? 'ImRabo',
              },
            );
          }

          messages.add(
            LlmMessage.tool(
              content: jsonEncode(
                result.success ? result.data : {'error': result.error},
              ),
              toolCallId: call.id,
              toolName: call.name,
            ),
          );
        }
      }

      return AgentResponse(
        content:
            lastAssistantContent ??
            'Execution stopped after reaching the configured limit of $configuredTurns iterations. Increase the limit in Settings > Configuration center > Agent execution.',
        requestId: request.id,
        executions: executions,
      );
    } finally {
      await _disconnectClients(clients);
    }
  }

  void _ensureExecutionDeadline(AgentRequest request) {
    final raw = request.metadata['execution_deadline'];
    if (raw is String) {
      final deadline = DateTime.tryParse(raw);
      if (deadline != null && DateTime.now().toUtc().isAfter(deadline)) {
        throw TimeoutException('Sub-agent execution deadline exceeded.');
      }
    }
  }

  Future<String?> _ensureRequiredPermission(String toolName) async {
    final normalized = toolName.toLowerCase();

    // Keep this mapping explicit: unrelated tools must not trigger an OS
    // permission prompt, and permission-sensitive tools must never bypass it.
    final AppPermission? permission;
    if (normalized == 'voice_listen' ||
        normalized.contains('microphone') ||
        normalized.contains('audio_record')) {
      permission = AppPermission.microphone;
    } else if (normalized.contains('camera') ||
        normalized.contains('photo_capture')) {
      permission = AppPermission.camera;
    } else if (normalized.contains('notification_schedule') ||
        normalized.contains('notification_send') ||
        normalized.contains('notification_show')) {
      permission = AppPermission.notifications;
    } else {
      permission = null;
    }

    if (permission == null) return null;

    final permissionLabel = switch (permission) {
      AppPermission.microphone => 'microphone',
      AppPermission.camera => 'camera',
      AppPermission.notifications => 'notification',
      AppPermission.photos => 'photo library',
      AppPermission.storage => 'storage',
    };

    try {
      final current = await permissionService.check(permission);
      if (current == AppPermissionStatus.granted ||
          current == AppPermissionStatus.limited) {
        return null;
      }

      // Ask through the native operating-system permission dialog before
      // invoking the tool. Never execute the tool after a denied request.
      final requested = await permissionService.request(permission);
      if (requested == AppPermissionStatus.granted ||
          requested == AppPermissionStatus.limited) {
        return null;
      }
      if (requested == AppPermissionStatus.permanentlyDenied) {
        return 'The $permissionLabel permission is permanently denied. The tool was not executed. Ask the user to open ImRabo in system app settings and grant $permissionLabel access, then retry.';
      }
      if (requested == AppPermissionStatus.unavailable) {
        return 'The $permissionLabel permission is unavailable on this device. The tool was not executed.';
      }
      return 'The $permissionLabel permission is required, but the user did not grant it. The tool was not executed. Explain why access is needed and ask the user to grant permission before retrying.';
    } catch (error, stackTrace) {
      developer.log(
        'Permission check/request failed for $toolName',
        name: 'AgentRuntime',
        error: error,
        stackTrace: stackTrace,
      );
      return 'Unable to verify the required $permissionLabel permission: $error. The tool was not executed. Ask the user to check the permission in system settings before retrying.';
    }
  }

  Future<dynamic> _buildUserContent(AgentRequest request) async {
    final rawAttachments = request.metadata['attachments'];
    if (rawAttachments is! List || rawAttachments.isEmpty) {
      return request.message;
    }

    final parts = <Map<String, dynamic>>[
      {'type': 'text', 'text': request.message},
    ];
    const textExtensions = {
      'txt',
      'md',
      'markdown',
      'json',
      'csv',
      'xml',
      'html',
      'yaml',
      'yml',
      'log',
      'dart',
      'py',
      'js',
      'ts',
      'sql',
    };

    for (final item in rawAttachments) {
      if (item is! Map) continue;
      final attachment = Map<String, dynamic>.from(item);
      final name = attachment['name']?.toString() ?? 'attachment';
      final path = attachment['path']?.toString();
      final mimeType = attachment['mimeType']?.toString() ?? '';
      final extension = attachment['extension']?.toString().toLowerCase() ?? '';

      if (path == null || path.isEmpty) {
        parts.add({
          'type': 'text',
          'text': 'Attached file: $name (local path unavailable).',
        });
        continue;
      }

      try {
        final file = File(path);
        if (!await file.exists()) {
          parts.add({
            'type': 'text',
            'text':
                'Attached file: $name (file is no longer available on this device).',
          });
          continue;
        }
        final length = await file.length();

        if (mimeType.startsWith('image/') && length <= 12 * 1024 * 1024) {
          final encoded = base64Encode(await file.readAsBytes());
          parts.add({
            'type': 'image_url',
            'image_url': {'url': 'data:$mimeType;base64,$encoded'},
          });
        } else if (textExtensions.contains(extension) && length <= 512 * 1024) {
          final text = await file.readAsString();
          parts.add({
            'type': 'text',
            'text':
                'File: $name\n\n${text.substring(0, text.length > 120000 ? 120000 : text.length)}',
          });
        } else {
          parts.add({
            'type': 'text',
            'text':
                'A file named "$name" is attached locally. The current OpenAI-compatible chat request does not include its binary contents. Do not claim to have inspected it; ask the user for a supported format or provider if its contents are needed.',
          });
        }
      } catch (error, stackTrace) {
        developer.log(
          'Unable to prepare chat attachment: $name',
          name: 'AgentRuntime',
          error: error,
          stackTrace: stackTrace,
        );
        parts.add({
          'type': 'text',
          'text': 'Attachment "$name" could not be read: $error',
        });
      }
    }

    return parts;
  }

  Future<ToolResult> _runSubAgent(
    AgentRequest parent,
    List<Tool> parentTools,
    Map<String, dynamic> arguments,
  ) async {
    final agentId = arguments['agent_id']?.toString() ?? '';
    final task = arguments['task']?.toString() ?? '';
    if (agentId.isEmpty || task.trim().isEmpty) {
      return ToolResult.failure('agent_id and task are required.');
    }
    final agent = await subAgentRegistry.getById(agentId);
    if (agent == null || !agent.enabled) {
      return ToolResult.failure(
        'Sub-agent is unavailable or disabled: $agentId',
      );
    }
    final missingConnectors = <String>[];
    for (final connectorId in agent.requiredConnectorIds) {
      final installed = await connectorInstallService.findInstalled(
        connectorId,
      );
      if (installed == null || !installed.enabled) {
        missingConnectors.add(connectorId);
      }
    }
    final missingBuiltins = agent.builtinDependencies
        .where((name) => !toolRegistry.contains(name))
        .toList(growable: false);
    if (missingConnectors.isNotEmpty || missingBuiltins.isNotEmpty) {
      return ToolResult.failure(
        'Sub-agent dependencies are unavailable. '
        'Connectors: ${missingConnectors.join(', ')}. '
        'Built-in tools: ${missingBuiltins.join(', ')}.',
      );
    }
    final installedConnectors = await connectorInstallService.installed();
    final availableConnectors = {
      for (final connector in installedConnectors.where((item) => item.enabled))
        connector.id: connector,
    };
    final declaredConnectorIds = <String>{
      ...agent.requiredConnectorIds,
      ...agent.optionalConnectorIds,
    }.intersection(availableConnectors.keys.toSet());
    final connectorToolPrefixes = <String>{};
    for (final connectorId in declaredConnectorIds) {
      final connector = availableConnectors[connectorId]!;
      if (connector.type == 'mcp' && connector.runtimeId != null) {
        connectorToolPrefixes.add(
          'mcp_${connector.runtimeId!.replaceAll('-', '')}_',
        );
      } else {
        connectorToolPrefixes.add('${connectorId}__');
      }
    }
    final allowedTools = parentTools
        .where(
          (tool) =>
              tool.name != 'list_sub_agents' && tool.name != 'run_sub_agent',
        )
        .where(
          (tool) =>
              agent.capabilities.contains(tool.name) ||
              agent.allowedActions.contains(tool.name) ||
              agent.builtinDependencies.contains(tool.name) ||
              connectorToolPrefixes.any(
                (prefix) => tool.name.startsWith(prefix),
              ) ||
              agent.mcpServerIds.any(
                (serverId) => tool.name.startsWith(
                  'mcp_${serverId.replaceAll('-', '')}_',
                ),
              ),
        )
        .map((tool) => tool.name)
        .toList(growable: false);
    final allowedServers = agent.mcpServerIds;
    final globalExecutionSettings = AgentExecutionSettings.decode(
      locator<SharedPref>().getString(AgentExecutionSettings.storageKey),
    );
    final context = arguments['context'] is Map
        ? Map<String, dynamic>.from(arguments['context'] as Map)
        : <String, dynamic>{};
    try {
      final result = await run(
        AgentRequest(
          id: 'sub-${DateTime.now().microsecondsSinceEpoch}',
          message: task,
          conversationId: parent.conversationId,
          metadata: {
            'sub_agent': true,
            'parent_request_id': parent.id,
            'agent_id': agent.id,
            'agent_name': agent.name,
            'system_instructions': agent.instructions,
            'allowed_tool_names': allowedTools,
            'allowed_mcp_server_ids': allowedServers,
            'execution_max_iterations': agent.maxIterations.clamp(
              1,
              globalExecutionSettings.subAgentMaxIterations,
            ),
            'execution_timeout_seconds': agent.timeoutSeconds.clamp(
              5,
              globalExecutionSettings.subAgentTimeoutSeconds,
            ),
            'execution_context': context,
            'working_memory_mode': agent.memoryMode,
            'execution_deadline': DateTime.now()
                .toUtc()
                .add(Duration(seconds: agent.timeoutSeconds))
                .toIso8601String(),
          },
        ),
      );
      return ToolResult.success({
        'agent_id': agent.id,
        'agent_name': agent.name,
        'content': result.content,
        'tool_executions': result.executions
            .map(
              (e) => {
                'tool': e.capabilityId,
                'success': e.success,
                'result': e.result,
                'error': e.error,
              },
            )
            .toList(),
      });
    } catch (error) {
      return ToolResult.failure('Sub-agent execution failed: $error');
    }
  }

  /// Loads MCP tools without making MCP availability mandatory.
  Future<void> _loadMcpTools({
    required List<Tool> tools,
    required List<McpClient> clients,
    Set<String>? allowedServerIds,
  }) async {
    List<McpServerConfig> allServers;

    try {
      allServers = await mcpLocalDataSource.getServers();
    } catch (error, stackTrace) {
      developer.log(
        'Unable to load MCP configurations. '
        'Continuing without MCP tools.',
        name: 'AgentRuntime',
        error: error,
        stackTrace: stackTrace,
      );

      return;
    }

    final enabledServers = allServers
        .where(
          (server) =>
              server.enabled &&
              (allowedServerIds == null ||
                  allowedServerIds.contains(server.id)),
        )
        .toList();

    for (final server in enabledServers) {
      McpClient? client;

      try {
        developer.log(
          'Connecting to MCP server: ${server.name}',
          name: 'AgentRuntime',
        );

        client = await _connectServer(server);

        // Register immediately for cleanup, even if discovery fails.
        clients.add(client);

        final serverTools = await client.listTools();

        var registeredCount = 0;

        for (final tool in serverTools) {
          final exposedName = _toolName(server, tool);

          // A conflicting MCP tool must not crash chat.
          if (tools.any((existing) => existing.name == exposedName)) {
            developer.log(
              'Skipping duplicate MCP tool: $exposedName',
              name: 'AgentRuntime',
            );

            continue;
          }

          tools.add(
            _McpToolAdapter(
              client: client,
              server: server,
              remoteTool: tool,
              exposedName: exposedName,
            ),
          );

          registeredCount++;
        }

        developer.log(
          'MCP server connected. '
          'Registered $registeredCount tools.',
          name: 'AgentRuntime',
        );
      } catch (error, stackTrace) {
        developer.log(
          'MCP server "${server.name}" is unavailable. '
          'Skipping this server and continuing chat.',
          name: 'AgentRuntime',
          error: error,
          stackTrace: stackTrace,
        );

        // If connection succeeded but tool discovery failed,
        // the client remains in the cleanup list.
        //
        // If connection failed, _connectServer handles cleanup.
        continue;
      }
    }
  }

  /// Executes either a built-in tool or an MCP tool.
  ///
  /// Tool errors are returned to the LLM rather than terminating chat.
  Future<ToolResult> _executeTool({
    required String callName,
    required Map<String, dynamic> arguments,
    required Map<String, Tool> toolsByName,
  }) async {
    final tool = toolsByName[callName];

    if (tool == null) {
      return ToolResult.failure('Unknown tool: $callName');
    }

    try {
      if (toolRegistry.contains(callName)) {
        return await toolExecutor.execute(callName, arguments);
      }

      return await tool.execute(arguments);
    } catch (error, stackTrace) {
      developer.log(
        'Tool execution failed: $callName',
        name: 'AgentRuntime',
        error: error,
        stackTrace: stackTrace,
      );

      return ToolResult.failure('Tool execution failed: $error');
    }
  }

  /// Connects to an individual MCP server.
  Future<McpClient> _connectServer(McpServerConfig server) async {
    final token = await mcpLocalDataSource.getToken(server.id);

    final client = McpStreamableHttpClient(
      dio: dio,
      endpoint: server.url,
      token: token,
    );

    try {
      await client.connect();
      return client;
    } catch (error) {
      try {
        await client.disconnect();
      } catch (_) {
        // Ignore cleanup failure.
      }

      throw StateError(
        'Unable to connect to MCP server "${server.name}": $error',
      );
    }
  }

  /// Disconnects all connected MCP clients in reverse order.
  Future<void> _disconnectClients(List<McpClient> clients) async {
    for (final client in clients.reversed) {
      try {
        await client.disconnect();
      } catch (error, stackTrace) {
        developer.log(
          'Failed to disconnect MCP client.',
          name: 'AgentRuntime',
          error: error,
          stackTrace: stackTrace,
        );

        // Continue cleaning up remaining clients.
      }
    }
  }

  String _toolName(McpServerConfig server, McpTool tool) {
    final serverPrefix = server.id.replaceAll('-', '');

    final safeToolName = tool.name.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');

    final availableToolLength = 64 - serverPrefix.length - 5;

    if (availableToolLength < 1 || safeToolName.isEmpty) {
      throw StateError('MCP server identifier or tool name is invalid.');
    }

    final truncatedLength = safeToolName.length < availableToolLength
        ? safeToolName.length
        : availableToolLength;

    return 'mcp_${serverPrefix}_'
        '${safeToolName.substring(0, truncatedLength)}';
  }
}

class _McpToolAdapter implements Tool {
  final McpClient client;
  final McpServerConfig server;
  final McpTool remoteTool;

  @override
  final String name;

  const _McpToolAdapter({
    required this.client,
    required this.server,
    required this.remoteTool,
    required String exposedName,
  }) : name = exposedName;

  @override
  String get description => '${remoteTool.description} (MCP: ${server.name})';

  @override
  Map<String, dynamic> get inputSchema => remoteTool.inputSchema;

  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    try {
      final result = await client.callTool(remoteTool.name, arguments);

      return result.success
          ? ToolResult.success(result.data)
          : ToolResult.failure(result.error ?? 'MCP tool execution failed.');
    } catch (error) {
      return ToolResult.failure('MCP tool execution failed: $error');
    }
  }
}

class _ListSubAgentsTool implements Tool {
  final SubAgentRegistry registry;
  const _ListSubAgentsTool(this.registry);
  @override
  String get name => 'list_sub_agents';
  @override
  String get description =>
      'List enabled specialist agents and their capabilities. Use this before delegating a task.';
  @override
  Map<String, dynamic> get inputSchema => {
    'type': 'object',
    'properties': {},
    'additionalProperties': false,
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    final agents = await registry.listEnabled();
    return ToolResult.success(
      agents
          .map(
            (a) => {
              'id': a.id,
              'name': a.name,
              'description': a.description,
              'capabilities': a.capabilities,
              'memory_mode': a.memoryMode,
            },
          )
          .toList(),
    );
  }
}

class _RunSubAgentTool implements Tool {
  final Future<ToolResult> Function(Map<String, dynamic>) callback;
  const _RunSubAgentTool(this.callback);
  @override
  String get name => 'run_sub_agent';
  @override
  String get description =>
      'Delegate a bounded specialist task to one enabled sub-agent. The specialist cannot delegate further.';
  @override
  Map<String, dynamic> get inputSchema => {
    'type': 'object',
    'properties': {
      'agent_id': {'type': 'string', 'description': 'ID from list_sub_agents'},
      'task': {
        'type': 'string',
        'description': 'One specific task for the specialist',
      },
      'context': {
        'type': 'object',
        'description': 'Relevant task context only',
      },
    },
    'required': ['agent_id', 'task'],
    'additionalProperties': false,
  };
  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) =>
      callback(arguments);
}
