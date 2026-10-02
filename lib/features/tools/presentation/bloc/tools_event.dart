sealed class ToolsEvent {
  const ToolsEvent();

  @override
  List<Object?> get props => [];
}

/// Load built-in tools and MCP tools.
final class ToolsStarted extends ToolsEvent {
  const ToolsStarted();
}

/// Reload everything.
final class ToolsRefreshed extends ToolsEvent {
  const ToolsRefreshed();
}

/// Reload only MCP-discovered tools.
final class McpToolsRefreshed extends ToolsEvent {
  const McpToolsRefreshed();
}
