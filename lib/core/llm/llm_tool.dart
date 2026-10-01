class LlmTool {
  final String id;
  final String name;
  final String description;
  final Map<String, dynamic> inputSchema;

  const LlmTool({
    required this.id,
    required this.name,
    required this.description,
    this.inputSchema = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'inputSchema': inputSchema,
    };
  }
}