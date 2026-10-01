import 'package:imrabo/core/agent/agent_request.dart';
import 'package:imrabo/core/agent/agent_response.dart';
import 'package:imrabo/core/llm/llm_client.dart';
import 'package:imrabo/core/llm/llm_message.dart';
import 'package:imrabo/features/tools/config/tool_executor.dart';
import 'package:imrabo/features/tools/config/tool_registry.dart';

class AgentRuntime {
  final LlmClient llmClient;
  final ToolRegistry toolRegistry;
  final ToolExecutor toolExecutor;

  const AgentRuntime({
    required this.llmClient,
    required this.toolRegistry,
    required this.toolExecutor,
  });

  Future<AgentResponse> run(AgentRequest request) async {
    final response = await llmClient.complete(
      LlmRequest(
        messages: [
          LlmMessage(role: LlmMessageRole.user, content: request.message),
        ],
        tools: LlmTool. toolRegistry.definitions.toList(),
      ),
    );

    return AgentResponse(content: response.content, requestId: request.id);
  }
}
// class AgentRuntime {
//   final LlmClient llmClient;

//   const AgentRuntime({required this.llmClient});

//   Future<AgentResponse> run(AgentRequest request) async {
//     final response = await llmClient.complete(
//       LlmRequest(
//         messages: [
//           LlmMessage(role: LlmMessageRole.user, content: request.message),
//         ],
//       ),
//     );

//     return AgentResponse(content: response.content, requestId: request.id);
//   }
// }
