import '../execution/execution_context.dart';
import '../execution/execution_engine.dart';
import '../llm/llm_client.dart';
import '../llm/llm_message.dart';
import '../llm/llm_tool.dart';
import '../capabilities/capability_registry.dart';
import 'agent_context.dart';

class AgentLoop {
  final LlmClient llmClient;
  final CapabilityRegistry capabilityRegistry;
  final ExecutionEngine executionEngine;

  const AgentLoop({
    required this.llmClient,
    required this.capabilityRegistry,
    required this.executionEngine,
  });

  Future<AgentLoopResult> run({
    required AgentContext context,
    required ExecutionContext executionContext,
  }) async {
    var currentContext = context;

    final executions = <AgentLoopExecution>[];

    for (var iteration = 0; iteration < 20; iteration++) {
      final tools = capabilityRegistry.definitions
          .map(
            (definition) => LlmTool(
              id: definition.id,
              name: definition.name,
              description: definition.description,
              inputSchema: definition.inputSchema,
            ),
          )
          .toList();

      final response = await llmClient.complete(
        LlmRequest(
          messages: currentContext.messages,
          tools: tools,
        ),
      );

      if (!response.hasToolCalls) {
        return AgentLoopResult(
          content: response.content,
          context: currentContext.addMessage(
            LlmMessage.assistant(
              response.content,
            ),
          ),
          executions: executions,
        );
      }

      currentContext = currentContext.addMessage(
        LlmMessage.assistant(
          response.content,
        ),
      );

      for (final toolCall in response.toolCalls) {
        final result = await executionEngine.execute(
          capabilityId: toolCall.name,
          arguments: toolCall.arguments,
          context: executionContext,
        );

        executions.add(
          AgentLoopExecution(
            capabilityId: toolCall.name,
            arguments: toolCall.arguments,
            result: result.data,
            success: result.success,
            error: result.error,
          ),
        );

        currentContext = currentContext.addMessage(
          LlmMessage.tool(
            content: result.success
                ? _serializeResult(result.data)
                : result.error ??
                    'Capability execution failed.',
            toolCallId: toolCall.id,
            toolName: toolCall.name,
          ),
        );
      }
    }

    throw StateError(
      'Agent execution exceeded the maximum '
      'number of iterations.',
    );
  }

  String _serializeResult(dynamic value) {
    if (value == null) {
      return 'null';
    }

    return value.toString();
  }
}

class AgentLoopResult {
  final String content;
  final AgentContext context;
  final List<AgentLoopExecution> executions;

  const AgentLoopResult({
    required this.content,
    required this.context,
    required this.executions,
  });
}

class AgentLoopExecution {
  final String capabilityId;
  final Map<String, dynamic> arguments;
  final dynamic result;
  final bool success;
  final String? error;

  const AgentLoopExecution({
    required this.capabilityId,
    required this.arguments,
    this.result,
    required this.success,
    this.error,
  });
}