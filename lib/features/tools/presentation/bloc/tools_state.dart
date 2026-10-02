import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:imrabo/features/mcp/data/models/mcp_tool.dart';
import 'package:imrabo/features/tools/config/tool.dart';

enum ToolsStatus { initial, loading, loaded, refreshing, failure }

class McpServerToolsState {
  final McpServerConfig server;
  final List<McpTool> tools;
  final String? error;

  const McpServerToolsState({
    required this.server,
    this.tools = const [],
    this.error,
  });

  McpServerToolsState copyWith({
    McpServerConfig? server,
    List<McpTool>? tools,
    String? error,
    bool clearError = false,
  }) {
    return McpServerToolsState(
      server: server ?? this.server,
      tools: tools ?? this.tools,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [server, tools, error];
}

class ToolsState {
  final ToolsStatus status;

  /// Registered built-in tools.
  final List<Tool> builtinTools;

  /// Enabled MCP servers and their discovered tools.
  final List<McpServerToolsState> mcpServers;

  final String? error;

  const ToolsState({
    this.status = ToolsStatus.initial,
    this.builtinTools = const [],
    this.mcpServers = const [],
    this.error,
  });

  ToolsState copyWith({
    ToolsStatus? status,
    List<Tool>? builtinTools,
    List<McpServerToolsState>? mcpServers,
    String? error,
    bool clearError = false,
  }) {
    return ToolsState(
      status: status ?? this.status,
      builtinTools: builtinTools ?? this.builtinTools,
      mcpServers: mcpServers ?? this.mcpServers,
      error: clearError ? null : error ?? this.error,
    );
  }

  int get builtinToolCount => builtinTools.length;

  int get enabledMcpServerCount => mcpServers.length;

  int get mcpToolCount {
    return mcpServers.fold(0, (total, server) => total + server.tools.length);
  }

  @override
  List<Object?> get props => [status, builtinTools, mcpServers, error];
}
