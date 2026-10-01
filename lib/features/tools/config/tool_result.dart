class ToolResult {
  final bool success;
  final dynamic data;
  final String? error;

  const ToolResult({required this.success, this.data, this.error});

  const ToolResult.success(dynamic data)
    : success = true,
      data = data,
      error = null;

  const ToolResult.failure(String error)
    : success = false,
      data = null,
      error = error;
}
