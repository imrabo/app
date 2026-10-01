import '../execution/execution_context.dart';
import '../logging/logger.dart';
import '../llm/llm_message.dart';
import 'agent_context.dart';
import 'agent_loop.dart';
import 'agent_request.dart';
import 'agent_response.dart';
import 'agent_state.dart';

class AgentRuntime {
  final AgentLoop agentLoop;
  final Logger logger;

  AgentState _state = const AgentState();

  AgentRuntime({
    required this.agentLoop,
    required this.logger,
  });

  AgentState get state => _state;

  Future<AgentResponse> run(
    AgentRequest request,
  ) async {
    _state = const AgentState.running();

    try {
      await logger.info(
        'Agent request started',
        metadata: {
          'requestId': request.id,
          'conversationId':
              request.conversationId,
        },
      );

      final messages = <LlmMessage>[
        LlmMessage.user(
          request.message,
        ),
      ];

      final context = AgentContext(
        messages: messages,
        metadata: request.metadata,
      );

      final executionContext = ExecutionContext(
        executionId: request.id,
        conversationId:
            request.conversationId,
        metadata: request.metadata,
      );

      final result = await agentLoop.run(
        context: context,
        executionContext: executionContext,
      );

      _state = const AgentState.completed();

      await logger.info(
        'Agent request completed',
        metadata: {
          'requestId': request.id,
        },
      );

      return AgentResponse(
        requestId: request.id,
        content: result.content,
        executions: result.executions
            .map(
              (execution) => AgentToolExecution(
                capabilityId:
                    execution.capabilityId,
                arguments:
                    execution.arguments,
                result: execution.result,
                success: execution.success,
                error: execution.error,
              ),
            )
            .toList(),
      );
    } catch (error, stackTrace) {
      _state = const AgentState().failed(
        'Agent execution failed.',
      );

      await logger.error(
        'Agent request failed',
        metadata: {
          'requestId': request.id,
          'error': error.toString(),
          'stackTrace': stackTrace.toString(),
        },
      );

      rethrow;
    }
  }
}