import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:imrabo/features/sub_agents/domain/entities/sub_agent_definition.dart';

void main() {
  test('manifest round trips', () {
    final definition = SubAgentDefinition.create(
      id: 'research',
      name: 'Research',
      description: 'Research topics',
      instructions: 'Verify claims',
      capabilities: const ['web_search'],
    );

    final decoded = SubAgentDefinition.fromJson(
      jsonDecode(definition.exportJson()) as Map<String, dynamic>,
    );

    expect(decoded.id, definition.id);
    expect(decoded.capabilities, definition.capabilities);
    expect(decoded.maxDelegationDepth, 0);
  });

  test('reject unsupported schema', () {
    expect(
      () => SubAgentDefinition.fromJson({'schema_version': 99}),
      throwsFormatException,
    );
  });

  test('reject recursive delegation', () {
    final json = SubAgentDefinition.create(
      id: 'x',
      name: 'X',
      description: 'x',
      instructions: 'x',
    ).toJson();
    json['execution'] = {'max_delegation_depth': 1};

    expect(
      () => SubAgentDefinition.fromJson(json),
      throwsFormatException,
    );
  });

  test('accept configured iteration limit within supported range', () {
    final json = SubAgentDefinition.create(
      id: 'x',
      name: 'X',
      description: 'x',
      instructions: 'x',
    ).toJson();
    json['execution'] = {'max_iterations': 50};

    final definition = SubAgentDefinition.fromJson(json);

    expect(definition.maxIterations, 50);
  });

  test('reject iteration limit outside supported range', () {
    final json = SubAgentDefinition.create(
      id: 'x',
      name: 'X',
      description: 'x',
      instructions: 'x',
    ).toJson();
    json['execution'] = {'max_iterations': 101};

    expect(
      () => SubAgentDefinition.fromJson(json),
      throwsFormatException,
    );
  });
}
