import '../../features/sub_agents/domain/entities/sub_agent_definition.dart';
import '../../features/sub_agents/domain/usecases/sub_agent_use_cases.dart';

/// Local catalogue for user-defined specialist agents.
class SubAgentRegistry {
  final SubAgentUseCases useCases;
  const SubAgentRegistry({required this.useCases});

  Future<List<SubAgentDefinition>> listEnabled() async =>
      (await useCases.list())
          .where((agent) => agent.enabled)
          .toList(growable: false);

  Future<SubAgentDefinition?> getById(String id) => useCases.getById(id);

  Future<List<Map<String, dynamic>>> capabilityCatalogue() async =>
      (await listEnabled())
          .map(
            (agent) => {
              'id': agent.id,
              'name': agent.name,
              'description': agent.description,
              'capabilities': agent.capabilities,
            },
          )
          .toList(growable: false);
}
