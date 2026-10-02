class Conversation {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? lastMessageAt;
  final Map<String, dynamic>? metadata;

  const Conversation({
    required this.id,
    required this.title,
    required this.createdAt,
    this.updatedAt,
    this.lastMessageAt,
    this.metadata,
  });
}
