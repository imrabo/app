import 'dart:convert';

import 'package:dio/dio.dart';

import '../models/mcp_tool.dart';

abstract interface class McpClient {
  Future<void> connect();

  Future<void> disconnect();

  Future<List<McpTool>> listTools();

  Future<McpToolResult> callTool(String name, Map<String, dynamic> arguments);
}

class McpToolResult {
  final bool success;
  final Object? data;
  final String? error;

  const McpToolResult({required this.success, this.data, this.error});
}

class McpStreamableHttpClient implements McpClient {
  final Dio _dio;
  final Uri _endpoint;
  final String? _token;
  String? _sessionId;
  String _protocolVersion = '2025-03-26';
  int _nextId = 1;
  bool _connected = false;

  McpStreamableHttpClient({
    required Dio dio,
    required String endpoint,
    String? token,
  }) : _dio = dio,
       _endpoint = Uri.parse(endpoint),
       _token = token;

  @override
  Future<void> connect() async {
    if (_connected) return;
    final result = await _request('initialize', {
      'protocolVersion': _protocolVersion,
      'capabilities': <String, dynamic>{},
      'clientInfo': {'name': 'ImRabo', 'version': '1.0.0'},
    });
    if (result is! Map) {
      throw const FormatException('MCP initialize response is invalid.');
    }
    final serverVersion = result['protocolVersion'];
    if (serverVersion is String && serverVersion.isNotEmpty) {
      _protocolVersion = serverVersion;
    }
    await _notifyInitialized();
    _connected = true;
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
    _sessionId = null;
  }

  @override
  Future<List<McpTool>> listTools() async {
    _requireConnected();
    final result = await _request('tools/list', const {});
    if (result is! Map || result['tools'] is! List) {
      throw const FormatException('MCP tools/list response is invalid.');
    }
    return (result['tools'] as List).map((item) {
      if (item is! Map) {
        throw const FormatException('MCP tool definition is invalid.');
      }
      final tool = Map<String, dynamic>.from(item);
      return McpTool(
        name: tool['name'] as String,
        description: tool['description'] as String? ?? '',
        inputSchema: Map<String, dynamic>.from(
          tool['inputSchema'] as Map? ?? const {},
        ),
      );
    }).toList();
  }

  @override
  Future<McpToolResult> callTool(
    String name,
    Map<String, dynamic> arguments,
  ) async {
    _requireConnected();
    final result = await _request('tools/call', {
      'name': name,
      'arguments': arguments,
    });
    if (result is! Map) {
      throw const FormatException('MCP tools/call response is invalid.');
    }
    final response = Map<String, dynamic>.from(result);
    final isError = response['isError'] == true;
    return McpToolResult(
      success: !isError,
      data: response['structuredContent'] ?? response['content'] ?? response,
      error: isError ? _contentText(response['content']) : null,
    );
  }

  Future<dynamic> _request(String method, Map<String, dynamic> params) async {
    final id = _nextId++;
    final payload = {
      'jsonrpc': '2.0',
      'id': id,
      'method': method,
      'params': params,
    };
    final response = await _send(
      payload,
      includeProtocolVersion: method != 'initialize',
    );
    final body = _decodeBody(response.data, requestId: id);
    if (body is! Map) {
      throw const FormatException('MCP response did not contain a result.');
    }
    final responseMap = Map<String, dynamic>.from(body);
    if (responseMap['id'] != id) {
      throw StateError('MCP $method response id did not match the request.');
    }
    if (responseMap['error'] is Map) {
      final error = Map<String, dynamic>.from(responseMap['error'] as Map);
      throw StateError('MCP $method failed: ${error['message'] ?? error}');
    }
    if (!responseMap.containsKey('result')) {
      throw StateError('MCP $method response is missing its result.');
    }
    return responseMap['result'];
  }

  Future<void> _notifyInitialized() async {
    await _send({
      'jsonrpc': '2.0',
      'method': 'notifications/initialized',
    }, allowEmpty: true);
  }

  Future<Response<dynamic>> _send(
    Map<String, dynamic> payload, {
    bool allowEmpty = false,
    bool includeProtocolVersion = true,
  }) async {
    final headers = <String, dynamic>{
      'Content-Type': 'application/json',
      'Accept': 'application/json, text/event-stream',
    };
    if (includeProtocolVersion) {
      headers['MCP-Protocol-Version'] = _protocolVersion;
    }
    if (_sessionId != null) {
      headers['Mcp-Session-Id'] = _sessionId;
    }
    final token = _token?.trim();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    final response = await _dio.post<dynamic>(
      _endpoint.toString(),
      data: payload,
      options: Options(
        headers: headers,
        responseType: ResponseType.plain,
        validateStatus: (status) =>
            status != null && status >= 200 && status < 300,
      ),
    );
    final sessionHeader = response.headers.value('Mcp-Session-Id');
    if (sessionHeader != null) _sessionId = sessionHeader;
    if (allowEmpty &&
        (response.data == null || response.data.toString().isEmpty)) {
      return response;
    }
    return response;
  }

  dynamic _decodeBody(dynamic data, {required int requestId}) {
    if (data is Map) return data;
    if (data is! String || data.trim().isEmpty) return null;
    final source = data.trim();
    if (source.startsWith('{')) return jsonDecode(source);

    for (final event in source.split(RegExp(r'\r?\n\r?\n'))) {
      final eventData = event
          .split(RegExp(r'\r?\n'))
          .where((line) => line.startsWith('data:'))
          .map((line) => line.substring(5).trim())
          .join('\n');
      if (eventData.isEmpty) continue;
      final decoded = jsonDecode(eventData);
      if (decoded is Map && decoded['id'] == requestId) return decoded;
    }
    return null;
  }

  String? _contentText(dynamic content) {
    if (content is! List) return content?.toString();
    final text = content
        .whereType<Map>()
        .where((entry) => entry['type'] == 'text')
        .map((entry) => entry['text']?.toString() ?? '')
        .where((value) => value.isNotEmpty)
        .join('\n');
    return text.isEmpty ? 'MCP tool execution failed.' : text;
  }

  void _requireConnected() {
    if (!_connected) throw StateError('MCP client is not connected.');
  }
}
