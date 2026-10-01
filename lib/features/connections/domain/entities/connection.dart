import '../../data/enums/connection_status_enum.dart';
import 'connection_config.dart';

class Connection {
  final String id;
  final String name;
  final String type;
  final ConnectionStatus status;
  final ConnectionConfig config;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata;

  const Connection({
    required this.id,
    required this.name,
    required this.type,
    required this.status,
    required this.config,
    required this.createdAt,
    this.updatedAt,
    this.metadata,
  });
}