import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:imrabo/features/sub_agents/domain/entities/sub_agent_definition.dart';

void main() {
  test('manifest round trips', () {
    final a = SubAgentDefinition.create(
      id: 'research',
      name: 'Research',
      description: 'Research topics',
      instructions: 'Verify claims',
      capabilities: const ['web_search'],
    );
    final b = SubAgentDefinition.fromJson(
      jsonDecode(a.exportJson()) as Map<String, dynamic>,
    );
    expect(b.id, a.id);
    expect(b.capabilities, a.capabilities);
    expect(b.maxDelegationDepth, 0);
  });
  test('reject unsupported schema', () {
    expect(
      () => SubAgentDefinition.fromJson({'schema_version': 99}),
      throwsFormatException,
    );
  });
  test('reject recursive delegation', () {
    final a = SubAgentDefinition.create(
      id: 'x',
      name: 'X',
      description: 'x',
      instructions: 'x',
    ).toJson();
    a['execution'] = {'max_delegation_depth': 1};
    expect(() => SubAgentDefinition.fromJson(a), throwsFormatException);
  });
  test('reject unbounded iterations', () {
    final a = SubAgentDefinition.create(
      id: 'x',
      name: 'X',
      description: 'x',
      instructions: 'x',
    ).toJson();
    a['execution'] = {'max_iterations': 50};
    expect(() => SubAgentDefinition.fromJson(a), throwsFormatException);
  });
}
