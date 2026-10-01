import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:imrabo/features/mcp/data/datasources/mcp_client.dart';

void main() {
  test(
    'initializes, lists tools, and invokes tools with session and token',
    () async {
      final adapter = _McpAdapter();
      final client = McpStreamableHttpClient(
        dio: Dio()..httpClientAdapter = adapter,
        endpoint: 'https://mcp.example.com/mcp',
        token: 'mcp-test-token',
      );

      await client.connect();
      final tools = await client.listTools();
      final result = await client.callTool('lookup', {'query': 'hello'});

      expect(tools.single.name, 'lookup');
      expect(result.success, isTrue);
      expect(result.data, [
        {'type': 'text', 'text': 'found'},
      ]);
      expect(adapter.requests, hasLength(4));
      expect(
        adapter.requests.first.headers.containsKey('MCP-Protocol-Version'),
        isFalse,
      );
      expect(adapter.requests[1].headers['Mcp-Session-Id'], 'session-1');
      expect(
        adapter.requests.last.headers['Authorization'],
        'Bearer mcp-test-token',
      );
      expect(adapter.requests.last.data['method'], 'tools/call');
      expect(adapter.requests.last.data['params']['arguments'], {
        'query': 'hello',
      });

      await client.disconnect();
    },
  );
}

class _McpAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final payload = options.data is String
        ? jsonDecode(options.data as String) as Map<String, dynamic>
        : Map<String, dynamic>.from(options.data as Map);
    final method = payload['method'] as String;
    if (method == 'notifications/initialized') {
      return ResponseBody.fromString('', 202);
    }

    final id = payload['id'];
    final result = switch (method) {
      'initialize' => {
        'protocolVersion': '2025-03-26',
        'capabilities': {'tools': {}},
        'serverInfo': {'name': 'test', 'version': '1'},
      },
      'tools/list' => {
        'tools': [
          {
            'name': 'lookup',
            'description': 'Find a record.',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'query': {'type': 'string'},
              },
            },
          },
        ],
      },
      'tools/call' => {
        'content': [
          {'type': 'text', 'text': 'found'},
        ],
      },
      _ => throw StateError('Unexpected MCP method: $method'),
    };
    return ResponseBody.fromString(
      jsonEncode({'jsonrpc': '2.0', 'id': id, 'result': result}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        'Mcp-Session-Id': ['session-1'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
