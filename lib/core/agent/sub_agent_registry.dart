import 'dart:convert';
import 'sub_agent_executor.dart';
import '../../features/sub_agents/domain/entities/sub_agent_definition.dart';
import '../../features/sub_agents/domain/usecases/sub_agent_use_cases.dart';
class SubAgentRegistry {
  final SubAgentUseCases useCases;
  final SubAgentExecutor executor;
  const SubAgentRegistry({required this.useCases,required this.executor});
  Future<List<SubAgentDefinition>> listEnabled() async=>(await useCases.list()).where((a)=>a.enabled).toList(growable:false);
  Future<List<Map<String,dynamic>>> capabilityCatalogue() async=>(await listEnabled()).map((a)=>{'id':a.id,'name':a.name,'description':a.description,'capabilities':a.capabilities}).toList(growable:false);
  Future<String> run({required String parentRequestId,required String agentId,required String task,Map<String,dynamic> context=const {},required List<String> availableCapabilities}) async {
    final agent=await useCases.getById(agentId);
    if(agent==null||!agent.enabled) throw StateError('Sub-agent is not available: $agentId');
    final result=await executor.execute(parentRequestId:parentRequestId,agent:agent,task:task,context:context,availableCapabilities:availableCapabilities);
    return jsonEncode({'agent_id':agent.id,'success':true,'content':result.content,'executions':result.executions.map((e)=>{'capability':e.capabilityId,'success':e.success,'result':e.result,'error':e.error}).toList()});
  }
}
