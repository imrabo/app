class ToolResult {
  final bool success;
  final dynamic data;
  final String? error;

  const ToolResult({required this.success, this.data, this.error});

  const ToolResult.success(this.data) : success = true, error = null;

  const ToolResult.failure(String this.error) : success = false, data = null;
}
