import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:imrabo/core/agent/agent_request.dart';
import 'package:imrabo/core/agent/agent_response.dart';
import 'package:imrabo/core/llm/llm_client.dart';
import 'package:imrabo/core/llm/llm_client_resolver.dart';
import 'package:imrabo/core/llm/llm_configuration.dart';
import 'package:imrabo/core/llm/llm_message.dart';
import 'package:imrabo/features/tools/config/tool_executor.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';
import 'package:imrabo/features/settings/domain/repositories/settings_repository.dart';
import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/features/settings/data/enums/llm_provider_type_enum.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_client.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_local_data_source.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:imrabo/features/mcp/data/models/mcp_tool.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

class AgentRuntime {
  final LlmClientResolver llmClientResolver;
  final SettingsRepository settingsRepository;
  final SecureStorageService secureStorage;
  final McpLocalDataSource mcpLocalDataSource;
  final Dio dio;
  final ToolRegistry toolRegistry;
  final ToolExecutor toolExecutor;

  const AgentRuntime({
    required this.llmClientResolver,
    required this.settingsRepository,
    required this.secureStorage,
    required this.mcpLocalDataSource,
    required this.dio,
    required this.toolRegistry,
    required this.toolExecutor,
  });

  Future<AgentResponse> run(AgentRequest request) async {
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
    final tools = <Tool>[...toolRegistry.all];
    final clients = <McpClient>[];
    try {
      for (final server in mcpLocalDataSource
          .getServers()
          .where((server) => server.enabled)) {
        final client = await _connectServer(server);
        clients.add(client);
        final serverTools = await client.listTools();
        for (final tool in serverTools) {
          final exposedName = _toolName(server, tool);
          if (tools.any((existing) => existing.name == exposedName)) {
            throw StateError('Duplicate MCP tool name: $exposedName');
          }
          tools.add(
            _McpToolAdapter(
              client: client,
              server: server,
              remoteTool: tool,
              exposedName: exposedName,
            ),
          );
        }
      }

      final toolsByName = {for (final tool in tools) tool.name: tool};
      final messages = <LlmMessage>[
        LlmMessage(role: LlmMessageRole.user, content: request.message),
      ];

      for (var turn = 0; turn < 5; turn++) {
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
        if (!response.hasToolCalls) {
          return AgentResponse(
            content: response.content,
            requestId: request.id,
          );
        }

        messages.add(
          LlmMessage.assistant(
            response.content,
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

        for (final call in response.toolCalls) {
          final tool = toolsByName[call.name];
          ToolResult result;
          if (tool == null) {
            result = ToolResult.failure('Unknown tool: ${call.name}');
          } else if (toolRegistry.contains(call.name)) {
            result = await toolExecutor.execute(call.name, call.arguments);
          } else {
            try {
              result = await tool.execute(call.arguments);
            } catch (error) {
              result = ToolResult.failure('MCP tool execution failed: $error');
            }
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
      throw StateError('The agent exceeded the maximum of five tool turns.');
    } finally {
      for (final client in clients.reversed) {
        await client.disconnect();
      }
    }
  }

  Future<McpClient> _connectServer(McpServerConfig server) async {
    final client = McpStreamableHttpClient(
      dio: dio,
      endpoint: server.url,
      token: await mcpLocalDataSource.getToken(server.id),
    );
    try {
      await client.connect();
      return client;
    } catch (error) {
      await client.disconnect();
      throw StateError('Unable to connect to MCP server "${server.name}": $error');
    }
  }

  String _toolName(McpServerConfig server, McpTool tool) {
    final serverPrefix = server.id.replaceAll('-', '');
    final safeToolName = tool.name.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    final availableToolLength = 64 - serverPrefix.length - 5;
    if (availableToolLength < 1 || safeToolName.isEmpty) {
      throw StateError('MCP server identifier is too long.');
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
    final result = await client.callTool(remoteTool.name, arguments);
    return result.success
        ? ToolResult.success(result.data)
        : ToolResult.failure(result.error ?? 'MCP tool execution failed.');
  }
}
