import 'agent_request.dart';
import 'agent_response.dart';
import 'agent_runtime.dart';

class AgentLoop {
  final AgentRuntime runtime;

  AgentLoop({required this.runtime});

  Future<AgentResponse> run(AgentRequest request) async {
    return runtime.run(request);
  }
}
