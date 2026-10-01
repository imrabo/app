import 'package:imrabo/core/agent/agent_request.dart';
import 'package:imrabo/core/agent/agent_response.dart';
import 'package:imrabo/core/llm/llm_client.dart';
import 'package:imrabo/core/llm/llm_message.dart';

class AgentRuntime {
  final LlmClient llmClient;

  const AgentRuntime({required this.llmClient});

  Future<AgentResponse> run(AgentRequest request) async {
    final response = await llmClient.complete(
      LlmRequest(
        messages: [
          LlmMessage(role: LlmMessageRole.user, content: request.message),
        ],
      ),
    );

    return AgentResponse(content: response.content, requestId: request.id);
  }
}
