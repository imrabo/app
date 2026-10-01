abstract interface class McpTransport {
  Future<void> connect();

  Future<void> disconnect();

  Future<dynamic> send(dynamic message);
}
