import 'dart:convert';
import 'package:dio/dio.dart';
import '../../domain/entities/sub_agent_definition.dart';

class SubAgentCatalogEntry {
  final String id, name, description, category, version, manifestPath;
  const SubAgentCatalogEntry({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.version,
    required this.manifestPath,
  });
  factory SubAgentCatalogEntry.fromJson(Map<String, dynamic> json) {
    final id = json['id'], name = json['name'], manifest = json['manifest'];
    if (id is! String ||
        id.trim().isEmpty ||
        name is! String ||
        name.trim().isEmpty ||
        manifest is! String ||
        manifest.trim().isEmpty) {
      throw const FormatException(
        'Sub-agent catalog item requires id, name and manifest.',
      );
    }
    return SubAgentCatalogEntry(
      id: id,
      name: name,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      version: json['version'] as String? ?? '1.0.0',
      manifestPath: manifest,
    );
  }
}

class SubAgentCatalogManifest {
  final SubAgentCatalogEntry entry;
  final Map<String, dynamic> json;
  final SubAgentDefinition agent;
  final String? documentationContent;
  const SubAgentCatalogManifest({
    required this.entry,
    required this.json,
    required this.agent,
    this.documentationContent,
  });
}

class SubAgentCatalogDataSource {
  static const registryUrl =
      'https://raw.githubusercontent.com/imrabo/sub-agents/main/registry.json';
  static const rawBase =
      'https://raw.githubusercontent.com/imrabo/sub-agents/main/';
  final Dio dio;
  const SubAgentCatalogDataSource({required this.dio});
  Future<List<SubAgentCatalogEntry>> getAgents() async {
    final response = await dio.get<dynamic>(registryUrl);
    final root = _asMap(response.data);
    if (root['schemaVersion'] != 1 || root['agents'] is! List) {
      throw const FormatException(
        'Sub-agent registry has an unsupported format.',
      );
    }
    final entries = (root['agents'] as List)
        .map((e) => SubAgentCatalogEntry.fromJson(_asMap(e)))
        .toList(growable: false);
    final ids = entries.map((e) => e.id).toSet();
    if (ids.length != entries.length) {
      throw const FormatException('Sub-agent registry contains duplicate IDs.');
    }
    return entries;
  }

  Future<SubAgentCatalogManifest> getManifest(
    SubAgentCatalogEntry entry,
  ) async {
    final path = entry.manifestPath;
    if (path.startsWith('/') ||
        path.contains('..') ||
        path.contains('://') ||
        path.contains('\\') ||
        path.contains('?') ||
        path.contains('#')) {
      throw const FormatException('Sub-agent manifest path is invalid.');
    }
    final response = await dio.get<dynamic>('$rawBase$path');
    final json = _asMap(response.data);
    if (json['id'] != entry.id ||
        json['version'] != entry.version ||
        json['type'] != 'sub-agent') {
      throw const FormatException(
        'Manifest identity, type or version does not match its registry entry.',
      );
    }
    final agent = SubAgentDefinition.fromJson(json);
    String? documentationContent;
    final documentation = json['documentation'];
    if (documentation is String && documentation.trim().isNotEmpty) {
      final parts = path.split('/')..removeLast();
      final docPath = [...parts, documentation.trim()].join('/');
      if (documentation.startsWith('/') ||
          documentation.contains('..') ||
          documentation.contains(String.fromCharCode(92)) ||
          documentation.contains('://') ||
          documentation.contains('?') ||
          documentation.contains('#')) {
        throw const FormatException('Sub-agent documentation path is invalid.');
      }
      final docResponse = await dio.get<String>('$rawBase$docPath');
      if (docResponse.data is String) {
        documentationContent = docResponse.data as String;
      }
    }
    return SubAgentCatalogManifest(
      entry: entry,
      json: json,
      agent: agent,
      documentationContent: documentationContent,
    );
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    if (value is String) {
      final decoded = jsonDecode(value);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    }
    throw const FormatException(
      'Sub-agent catalog response must be a JSON object.',
    );
  }
}
