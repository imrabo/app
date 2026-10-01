import 'mcp_connection.dart';
import 'mcp_tool.dart';
import 'mcp_transport.dart';

class McpClient {
  final McpConnection connection;
  final McpTransport transport;

  McpClient({
    required this.connection,
    required this.transport,
  });

  Future<void> connect() {
    return transport.connect();
  }

  Future<void> disconnect() {
    return transport.disconnect();
  }

  Future<List<McpTool>> listTools() async {
    final response = await transport.send({
      'method': 'tools/list',
      'params': {},
    });

    return _parseTools(response);
  }

  Future<dynamic> callTool({
    required String name,
    required Map<String, dynamic> arguments,
  }) {
    return transport.send({
      'method': 'tools/call',
      'params': {
        'name': name,
        'arguments': arguments,
      },
    });
  }

  List<McpTool> _parseTools(
    dynamic response,
  ) {
    if (response is! Map<String, dynamic>) {
      return const [];
    }

    final rawTools = response['tools'];

    if (rawTools is! List) {
      return const [];
    }

    return rawTools
        .whereType<Map<String, dynamic>>()
        .map(
          (tool) => McpTool(
            name: tool['name']?.toString() ?? '',
            description:
                tool['description']?.toString() ?? '',
            inputSchema:
                tool['inputSchema']
                        as Map<String, dynamic>? ??
                    const {},
          ),
        )
        .where((tool) => tool.name.isNotEmpty)
        .toList();
  }
}