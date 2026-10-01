import 'package:imrabo/core/agent/agent_request.dart';
import 'package:imrabo/core/agent/agent_response.dart';
import 'package:imrabo/core/llm/llm_client.dart';
import 'package:imrabo/core/llm/llm_client_resolver.dart';
import 'package:imrabo/core/llm/llm_configuration.dart';
import 'package:imrabo/core/llm/llm_message.dart';
import 'package:imrabo/features/tools/config/tool_executor.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';
import 'package:imrabo/features/settings/domain/repositories/settings_repository.dart';

class AgentRuntime {
  final LlmClientResolver llmClientResolver;
  final SettingsRepository settingsRepository;
  final ToolRegistry toolRegistry;
  final ToolExecutor toolExecutor;

  const AgentRuntime({
    required this.llmClientResolver,
    required this.settingsRepository,
    required this.toolRegistry,
    required this.toolExecutor,
  });

  Future<AgentResponse> run(AgentRequest request) async {
    final settings = await settingsRepository.getLlmSettings();
    final llmClient = llmClientResolver.resolve(
      LlmConfiguration(
        provider: settings.llmProvider,
        baseUrl: settings.llmBaseUrl ?? '',
        model: settings.llmModel ?? '',
      ),
    );
    final response = await llmClient.complete(
      LlmRequest(
        messages: [
          LlmMessage(role: LlmMessageRole.user, content: request.message),
        ],
        tools: toolRegistry.all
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

    return AgentResponse(content: response.content, requestId: request.id);
  }
}
