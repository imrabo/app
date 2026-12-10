import '../entities/sub_agent_definition.dart';
import '../repositories/sub_agent_repository.dart';

class SubAgentUseCases {
  final SubAgentRepository repository;
  const SubAgentUseCases({required this.repository});
  Future<List<SubAgentDefinition>> list() => repository.getAll();
  Future<SubAgentDefinition?> getById(String id) => repository.getById(id);
  Future<void> save(SubAgentDefinition a) => repository.save(a);
  Future<void> delete(String id) => repository.delete(id);
  Future<void> setEnabled(String id, bool enabled) =>
      repository.setEnabled(id, enabled);
  Future<SubAgentDefinition> importJson(String content) =>
      repository.importJson(content);
  String exportJson(SubAgentDefinition a) => repository.exportJson(a);
}
