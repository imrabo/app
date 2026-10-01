import 'dart:convert';

import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/core/storage/shared_pref.dart';
import 'package:imrabo/features/mcp/data/models/mcp_server.dart';
import 'package:uuid/uuid.dart';

class McpLocalDataSource {
  static const String _serversKey = 'mcp_servers';
  static const Uuid _uuid = Uuid();

  final SharedPref preferences;
  final SecureStorageService secureStorage;

  const McpLocalDataSource({
    required this.preferences,
    required this.secureStorage,
  });

  List<McpServerConfig> getServers() {
    final encoded = preferences.getString(_serversKey);
    if (encoded == null || encoded.isEmpty) return const [];
    final decoded = jsonDecode(encoded);
    if (decoded is! List) {
      throw const FormatException('Saved MCP server list is invalid.');
    }
    return decoded
        .map(
          (entry) => McpServerConfig.fromJson(
            Map<String, dynamic>.from(entry as Map),
          ),
        )
        .toList();
  }

  Future<McpServerConfig> saveServer(McpServerConfig server) async {
    final servers = getServers();
    final index = servers.indexWhere((item) => item.id == server.id);
    if (index == -1) {
      servers.add(server);
    } else {
      servers[index] = server;
    }
    await _saveServers(servers);
    return server;
  }

  Future<McpServerConfig> createServer({
    required String name,
    required String url,
  }) async {
    return saveServer(
      McpServerConfig(
        id: _uuid.v4(),
        name: name.trim(),
        transport: 'streamableHttp',
        url: url.trim(),
      ),
    );
  }

  Future<void> deleteServer(String id) async {
    final servers = getServers()..removeWhere((server) => server.id == id);
    await _saveServers(servers);
    await secureStorage.delete(key: _tokenKey(id));
  }

  Future<void> setToken(String id, String token) async {
    if (token.trim().isEmpty) {
      await secureStorage.delete(key: _tokenKey(id));
    } else {
      await secureStorage.write(key: _tokenKey(id), value: token.trim());
    }
  }

  Future<String?> getToken(String id) {
    return secureStorage.read(key: _tokenKey(id));
  }

  Future<void> _saveServers(List<McpServerConfig> servers) async {
    final success = await preferences.setString(
      _serversKey,
      jsonEncode(servers.map((server) => server.toJson()).toList()),
    );
    if (!success) {
      throw StateError('Unable to persist MCP server configuration.');
    }
  }

  String _tokenKey(String id) => 'mcp_server_token_$id';
}