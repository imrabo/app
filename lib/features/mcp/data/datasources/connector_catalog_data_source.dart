import 'dart:convert';

import 'package:dio/dio.dart';

import '../models/connector_catalog_entry.dart';

class ConnectorCatalogDataSource {
  static const String registryUrl =
      'https://raw.githubusercontent.com/imrabo/connectors/main/registry.json';
  static const String _rawBase =
      'https://raw.githubusercontent.com/imrabo/connectors/main/';

  final Dio dio;

  const ConnectorCatalogDataSource({required this.dio});

  Future<List<ConnectorCatalogEntry>> getConnectors() async {
    final response = await dio.get<dynamic>(registryUrl);
    final body = _asMap(response.data);
    if (body['schemaVersion'] != 1 || body['connectors'] is! List) {
      throw const FormatException(
        'Connector registry has an unsupported format.',
      );
    }
    return (body['connectors'] as List)
        .map((entry) => ConnectorCatalogEntry.fromJson(_asMap(entry)))
        .toList(growable: false);
  }

  Future<ConnectorManifest> getManifest(ConnectorCatalogEntry entry) async {
    final path = entry.manifestPath;
    if (path.startsWith('/') ||
        path.contains('..') ||
        path.contains('://') ||
        path.contains(String.fromCharCode(92)) ||
        path.contains('?') ||
        path.contains('#')) {
      throw const FormatException('Connector manifest path is invalid.');
    }
    final response = await dio.get<dynamic>('$_rawBase$path');
    final manifest = ConnectorManifest.fromJson(_asMap(response.data));
    if (manifest.id != entry.id || manifest.connectorType != entry.type) {
      throw const FormatException(
        'Connector manifest ID does not match registry entry.',
      );
    }
    return manifest;
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is String) {
      final decoded = jsonDecode(value);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
    throw const FormatException(
      'Connector registry response must be a JSON object.',
    );
  }
}
