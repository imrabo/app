import '../../data/models/mcp_server.dart';

sealed class McpEvent {
  const McpEvent();

  @override
  List<Object?> get props => [];
}

/// Load all configured MCP servers.
final class McpServersLoadRequested extends McpEvent {
  const McpServersLoadRequested();
}

/// Create a new MCP server.
final class McpServerCreateRequested extends McpEvent {
  final String name;
  final String url;

  const McpServerCreateRequested({required this.name, required this.url});

  @override
  List<Object?> get props => [name, url];
}

/// Save/update an MCP server.
final class McpServerSaveRequested extends McpEvent {
  final McpServerConfig server;

  const McpServerSaveRequested({required this.server});

  @override
  List<Object?> get props => [server];
}

/// Delete an MCP server.
final class McpServerDeleteRequested extends McpEvent {
  final String serverId;

  const McpServerDeleteRequested({required this.serverId});

  @override
  List<Object?> get props => [serverId];
}

/// Enable/disable an MCP server.
final class McpServerEnabledChanged extends McpEvent {
  final String serverId;
  final bool enabled;

  const McpServerEnabledChanged({
    required this.serverId,
    required this.enabled,
  });

  @override
  List<Object?> get props => [serverId, enabled];
}

/// Set/update an MCP server token.
final class McpServerTokenSetRequested extends McpEvent {
  final String serverId;
  final String token;

  const McpServerTokenSetRequested({
    required this.serverId,
    required this.token,
  });

  @override
  List<Object?> get props => [serverId, token];
}

/// Connect to an MCP server.
final class McpServerConnectRequested extends McpEvent {
  final String serverId;

  const McpServerConnectRequested({required this.serverId});

  @override
  List<Object?> get props => [serverId];
}

/// Disconnect from an MCP server.
final class McpServerDisconnectRequested extends McpEvent {
  final String serverId;

  const McpServerDisconnectRequested({required this.serverId});

  @override
  List<Object?> get props => [serverId];
}

/// Load tools exposed by an MCP server.
final class McpToolsLoadRequested extends McpEvent {
  final String serverId;

  const McpToolsLoadRequested({required this.serverId});

  @override
  List<Object?> get props => [serverId];
}

/// Execute an MCP tool.
final class McpToolCallRequested extends McpEvent {
  final String serverId;
  final String toolName;
  final Map<String, dynamic> arguments;

  const McpToolCallRequested({
    required this.serverId,
    required this.toolName,
    this.arguments = const {},
  });

  @override
  List<Object?> get props => [serverId, toolName, arguments];
}

/// Clear the current error.
final class McpErrorCleared extends McpEvent {
  const McpErrorCleared();
}

/// Clear the last tool execution result.
final class McpToolResultCleared extends McpEvent {
  const McpToolResultCleared();
}
