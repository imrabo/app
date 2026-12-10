import 'dart:convert';

import '../../domain/entities/conversation.dart';

class ConversationModel extends Conversation {
  const ConversationModel({
    required super.id,
    required super.title,
    required super.createdAt,
    super.updatedAt,
    super.lastMessageAt,
    super.metadata,
  });

  factory ConversationModel.fromDatabaseRow(Map<String, dynamic> row) {
    final metadata = row['metadata'];
    return ConversationModel(
      id: row['id'] as String,
      title: row['title'] as String,
      createdAt: DateTime.parse(row['created_at'] as String),
      updatedAt: row['updated_at'] == null
          ? null
          : DateTime.parse(row['updated_at'] as String),
      lastMessageAt: row['last_message_at'] == null
          ? null
          : DateTime.parse(row['last_message_at'] as String),
      metadata: metadata == null
          ? null
          : Map<String, dynamic>.from(
              metadata is String
                  ? jsonDecode(metadata) as Map
                  : metadata as Map,
            ),
    );
  }

  Map<String, dynamic> toDatabaseRow() => {
    'id': id,
    'title': title,
    'created_at': createdAt.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    'last_message_at': lastMessageAt?.toIso8601String(),
    'metadata': metadata == null ? null : jsonEncode(metadata),
  };
}
