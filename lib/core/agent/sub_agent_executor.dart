import 'dart:async';
import 'package:uuid/uuid.dart';
import 'agent_execution_context.dart';
import 'agent_loop.dart';
import 'agent_request.dart';
import 'agent_response.dart';
import '../../features/sub_agents/domain/entities/sub_agent_definition.dart';

class SubAgentExecutor {
  final AgentLoop agentLoop;
  const SubAgentExecutor({required this.agentLoop});
  Future<AgentResponse> execute({
    required String parentRequestId,required SubAgentDefinition agent,
    required String task,Map<String,dynamic> context=const {},
    required List<String> availableCapabilities,
  }) async {
    if(!agent.enabled) throw StateError('Sub-agent is disabled');
    if(task.trim().isEmpty) throw ArgumentError('Task is required');
    final effective=agent.capabilities.where(availableCapabilities.contains).toList();
    final execution=AgentExecutionContext(executionId:const Uuid().v4(),
      parentRequestId:parentRequestId,agent:agent,effectiveCapabilities:effective,
      startedAt:DateTime.now().toUtc());
    final request=AgentRequest(id:execution.executionId,message:task,metadata:{
      'sub_agent':true,'parent_request_id':parentRequestId,'agent_id':agent.id,
      'agent_name':agent.name,'system_instructions':agent.instructions,
      'allowed_capabilities':effective,'working_memory_mode':agent.memoryMode,
      'execution_max_iterations':agent.maxIterations,'execution_context':context,
    });
    return agentLoop.run(request).timeout(Duration(seconds:agent.timeoutSeconds),
      onTimeout:()=>throw TimeoutException('Sub-agent ${agent.name} timed out'));
  }
}
