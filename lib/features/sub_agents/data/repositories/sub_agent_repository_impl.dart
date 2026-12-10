import 'dart:convert';
import '../../domain/entities/sub_agent_definition.dart';
import '../../domain/repositories/sub_agent_repository.dart';
import '../datasources/sub_agent_local_data_source.dart';

class SubAgentRepositoryImpl implements SubAgentRepository {
  final SubAgentLocalDataSource localDataSource;
  const SubAgentRepositoryImpl({required this.localDataSource});
  @override
  Future<List<SubAgentDefinition>> getAll() => localDataSource.getAll();
  @override
  Future<SubAgentDefinition?> getById(String id) => localDataSource.getById(id);
  @override
  Future<void> save(SubAgentDefinition agent) async {
    if (agent.name.trim().isEmpty ||
        agent.description.trim().isEmpty ||
        agent.instructions.trim().isEmpty) {
      throw ArgumentError('Name, description and instructions are required.');
    }
    await localDataSource.upsert(agent);
  }

  @override
  Future<void> delete(String id) => localDataSource.delete(id);
  @override
  Future<void> setEnabled(String id, bool enabled) =>
      localDataSource.setEnabled(id, enabled);
  @override
  Future<SubAgentDefinition> importJson(String content) async {
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Manifest must be a JSON object');
    }
    final agent = SubAgentDefinition.fromJson(decoded);
    await save(agent);
    return agent;
  }

  @override
  String exportJson(SubAgentDefinition agent) => agent.exportJson();
}
