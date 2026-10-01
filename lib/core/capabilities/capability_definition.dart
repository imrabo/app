import 'capability_type.dart';

class CapabilityDefinition {
  final String id;
  final String name;
  final String description;
  final CapabilityType type;
  final Map<String, dynamic> inputSchema;
  final List<String> permissions;
  final Map<String, dynamic> metadata;

  const CapabilityDefinition({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.inputSchema = const {},
    this.permissions = const [],
    this.metadata = const {},
  });
}