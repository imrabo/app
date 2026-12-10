import '../entities/sub_agent_definition.dart';

abstract interface class SubAgentRepository {
  Future<List<SubAgentDefinition>> getAll();
  Future<SubAgentDefinition?> getById(String id);
  Future<void> save(SubAgentDefinition agent);
  Future<void> delete(String id);
  Future<void> setEnabled(String id, bool enabled);
  Future<SubAgentDefinition> importJson(String content);
  String exportJson(SubAgentDefinition agent);
}
