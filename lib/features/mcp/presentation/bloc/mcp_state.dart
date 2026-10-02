import '../../data/datasources/mcp_client.dart';
import '../../data/models/mcp_server.dart';
import '../../data/models/mcp_tool.dart';

enum McpStatus {
  initial,
  loading,
  loaded,
  saving,
  connecting,
  connected,
  disconnecting,
  loadingTools,
  callingTool,
  success,
  failure,
}

class McpState {
  final McpStatus status;

  final List<McpServerConfig> servers;

  final String? selectedServerId;

  final List<McpTool> tools;

  final McpToolResult? toolResult;

  final String? errorMessage;

  const McpState({
    this.status = McpStatus.initial,
    this.servers = const [],
    this.selectedServerId,
    this.tools = const [],
    this.toolResult,
    this.errorMessage,
  });

  McpState copyWith({
    McpStatus? status,
    List<McpServerConfig>? servers,
    String? selectedServerId,
    bool clearSelectedServerId = false,
    List<McpTool>? tools,
    bool clearTools = false,
    McpToolResult? toolResult,
    bool clearToolResult = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return McpState(
      status: status ?? this.status,
      servers: servers ?? this.servers,
      selectedServerId: clearSelectedServerId
          ? null
          : selectedServerId ?? this.selectedServerId,
      tools: clearTools ? const [] : tools ?? this.tools,
      toolResult: clearToolResult ? null : toolResult ?? this.toolResult,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  McpServerConfig? get selectedServer {
    final id = selectedServerId;

    if (id == null) {
      return null;
    }

    for (final server in servers) {
      if (server.id == id) {
        return server;
      }
    }

    return null;
  }

  @override
  List<Object?> get props => [
    status,
    servers,
    selectedServerId,
    tools,
    toolResult,
    errorMessage,
  ];
}
