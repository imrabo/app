import '../../features/sub_agents/domain/entities/sub_agent_definition.dart';
class AgentExecutionContext {
  final String executionId,parentRequestId;
  final SubAgentDefinition agent;
  final List<String> effectiveCapabilities;
  final DateTime startedAt;
  const AgentExecutionContext({required this.executionId,required this.parentRequestId,required this.agent,required this.effectiveCapabilities,required this.startedAt});
}
