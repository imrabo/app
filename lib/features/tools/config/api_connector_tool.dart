import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:imrabo/core/services/secure_storage/secure_storage_service.dart';
import 'package:imrabo/features/tools/config/tool.dart';
import 'package:imrabo/features/tools/config/tool_result.dart';

/// Declarative HTTP tool. Only {{input.path}} placeholders are evaluated;
/// arbitrary expressions and scripts are never executed.
class ApiConnectorTool implements Tool {
  final String connectorId, toolName, toolDescription, baseUrl, method, path;
  final Map<String, dynamic> schema, headers, queryParams, auth;
  final Object? bodyTemplate;
  final SecureStorageService secureStorage;
  final Dio dio;

  ApiConnectorTool({
    required this.connectorId,
    required this.toolName,
    required this.toolDescription,
    required this.schema,
    required this.baseUrl,
    required this.method,
    required this.path,
    required this.secureStorage,
    this.headers = const {},
    this.queryParams = const {},
    this.bodyTemplate,
    this.auth = const {'type': 'none'},
    Dio? dio,
  }) : dio =
           dio ??
           Dio(
             BaseOptions(
               connectTimeout: const Duration(seconds: 15),
               receiveTimeout: const Duration(seconds: 30),
               sendTimeout: const Duration(seconds: 15),
               followRedirects: false,
               maxRedirects: 0,
               responseType: ResponseType.json,
             ),
           ) {
    if (!{
      'GET',
      'POST',
      'PUT',
      'PATCH',
      'DELETE',
    }.contains(method.toUpperCase())) {
      throw ArgumentError.value(method, 'method', 'Unsupported HTTP method');
    }
    _validateUrl(baseUrl);
  }

  @override
  String get name => toolName;
  @override
  String get description => toolDescription;
  @override
  Map<String, dynamic> get inputSchema => schema;

  @override
  Future<ToolResult> execute(Map<String, dynamic> arguments) async {
    try {
      _validateArguments(arguments);
      final requestHeaders = <String, dynamic>{};
      for (final e in headers.entries) {
        requestHeaders[e.key] = _resolve(e.value, arguments);
      }
      await _applyAuth(requestHeaders);
      final base = Uri.parse(baseUrl);
      if (!path.startsWith('/') ||
          path.startsWith('//') ||
          path.contains(String.fromCharCode(92)) ||
          path.contains('?') ||
          path.contains('#') ||
          path.split('/').any((segment) => segment == '..' || segment == '.')) {
        throw const FormatException(
          'API tool path must be a safe path on the declared host.',
        );
      }
      final uri = base.resolve(path);
      _validateUrl(uri.toString());
      if (uri.scheme != base.scheme ||
          uri.host != base.host ||
          uri.port != base.port ||
          uri.userInfo.isNotEmpty ||
          uri.hasQuery ||
          uri.hasFragment) {
        throw const FormatException(
          'API tool path cannot change the declared API origin.',
        );
      }
      await _validateResolvedHost(uri.host);
      final query = <String, dynamic>{};
      for (final e in queryParams.entries) {
        query[e.key] = _resolve(e.value, arguments);
      }
      final body = bodyTemplate == null
          ? null
          : _resolve(bodyTemplate, arguments);
      final response = await dio.request<dynamic>(
        uri.toString(),
        data: body,
        queryParameters: query,
        options: Options(
          method: method.toUpperCase(),
          headers: requestHeaders,
          followRedirects: false,
          maxRedirects: 0,
          connectTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
          receiveDataWhenStatusError: false,
          validateStatus: (status) =>
              status != null && status >= 200 && status < 300,
        ),
      );
      return ToolResult.success(_decode(response.data));
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      return ToolResult.failure(
        status == null
            ? 'API request failed: ${e.message ?? 'network error'}'
            : 'API request failed with HTTP $status.',
      );
    } catch (e) {
      return ToolResult.failure('API tool failed: $e');
    }
  }

  void _validateArguments(Map<String, dynamic> arguments) {
    final required = schema['required'];
    if (required is List) {
      for (final key in required) {
        if (key is String &&
            (!arguments.containsKey(key) || arguments[key] == null)) {
          throw FormatException('Missing required tool argument: $key');
        }
      }
    }
    final properties = schema['properties'];
    if (properties is! Map) return;
    if (schema['additionalProperties'] == false) {
      final unknown = arguments.keys
          .where((key) => !properties.containsKey(key))
          .toList();
      if (unknown.isNotEmpty) {
        throw FormatException(
          'Unexpected tool argument(s): ${unknown.join(', ')}',
        );
      }
    }
    for (final entry in arguments.entries) {
      final definition = properties[entry.key];
      if (definition is! Map || entry.value == null) continue;
      final type = definition['type']?.toString();
      final value = entry.value;
      final valid = switch (type) {
        'string' => value is String,
        'integer' => value is int,
        'number' => value is num,
        'boolean' => value is bool,
        'object' => value is Map,
        'array' => value is List,
        null => true,
        _ => false,
      };
      if (!valid) {
        throw FormatException('Argument "${entry.key}" must be $type.');
      }
      if (value is String) {
        final min = definition['minLength'];
        final max = definition['maxLength'];
        if (min is int && value.length < min) {
          throw FormatException('Argument "${entry.key}" is too short.');
        }
        if (max is int && value.length > max) {
          throw FormatException('Argument "${entry.key}" is too long.');
        }
      }
      final allowed = definition['enum'];
      if (allowed is List && !allowed.contains(value)) {
        throw FormatException(
          'Argument "${entry.key}" has an unsupported value.',
        );
      }
    }
  }

  Future<void> _applyAuth(Map<String, dynamic> headers) async {
    final type = auth['type'] ?? 'none';
    if (type == 'none') return;
    if (type == 'oauth2') {
      throw UnsupportedError(
        'OAuth2 requires the OAuth account manager and is not yet executable.',
      );
    }
    final ref = auth['secretRef'];
    final secret = ref is String
        ? await secureStorage.read(key: 'connector_secret_$ref')
        : null;
    switch (type) {
      case 'bearer':
        if (secret == null || secret.isEmpty) {
          throw StateError('Bearer credential is not configured.');
        }
        headers['Authorization'] = 'Bearer $secret';
        break;
      case 'apiKey':
        if (secret == null || secret.isEmpty) {
          throw StateError('API key is not configured.');
        }
        if ((auth['location'] ?? 'header') != 'header') {
          throw UnsupportedError('API keys are supported in headers only.');
        }
        headers[auth['name'] as String? ?? 'X-API-Key'] = secret;
        break;
      case 'basic':
        if (secret == null || secret.isEmpty) {
          throw StateError('Basic credential is not configured.');
        }
        headers['Authorization'] = 'Basic ${base64Encode(utf8.encode(secret))}';
        break;
      case 'custom':
        final configured = auth['headers'];
        if (configured is! Map) {
          throw const FormatException('Custom auth requires a headers map.');
        }
        for (final e in configured.entries) {
          final value = e.value;
          if (value is String && value.startsWith('secret:')) {
            final resolved = await secureStorage.read(
              key: 'connector_secret_${value.substring(7)}',
            );
            if (resolved == null) {
              throw StateError('Custom auth secret is missing.');
            }
            headers[e.key.toString()] = resolved;
          } else {
            headers[e.key.toString()] = value;
          }
        }
        break;
      default:
        throw UnsupportedError('Unsupported authentication type: $type');
    }
  }

  Object? _resolve(Object? value, Map<String, dynamic> input) {
    if (value is String) {
      final exact = RegExp(
        r'^\{\{input\.([a-zA-Z0-9_.-]+)\}\}$',
      ).firstMatch(value);
      if (exact != null) return _lookup(input, exact.group(1)!);
      return value.replaceAllMapped(
        RegExp(r'\{\{input\.([a-zA-Z0-9_.-]+)\}\}'),
        (m) => _lookup(input, m.group(1)!)?.toString() ?? '',
      );
    }
    if (value is Map) {
      return value.map((k, v) => MapEntry(k.toString(), _resolve(v, input)));
    }
    if (value is List) return value.map((v) => _resolve(v, input)).toList();
    return value;
  }

  Object? _lookup(Map<String, dynamic> input, String path) {
    Object? value = input;
    for (final part in path.split('.')) {
      if (value is Map) {
        value = value[part];
      } else {
        return null;
      }
    }
    return value;
  }

  Object? _decode(dynamic value) {
    if (value is String) {
      try {
        return jsonDecode(value);
      } catch (_) {
        return value;
      }
    }
    return value;
  }

  Future<void> _validateResolvedHost(String host) async {
    final literal = InternetAddress.tryParse(host);
    final addresses = literal == null
        ? await InternetAddress.lookup(host)
        : [literal];
    if (addresses.isEmpty || addresses.any(_isPrivateAddress)) {
      throw const FormatException(
        'API hostname resolves to a local or private network address.',
      );
    }
  }

  bool _isPrivateAddress(InternetAddress address) {
    final bytes = address.rawAddress;
    if (address.type == InternetAddressType.IPv4) {
      return bytes[0] == 10 ||
          (bytes[0] == 172 && bytes[1] >= 16 && bytes[1] <= 31) ||
          (bytes[0] == 192 && bytes[1] == 168) ||
          bytes[0] == 127 ||
          bytes[0] == 0 ||
          (bytes[0] == 169 && bytes[1] == 254) ||
          (bytes[0] == 100 && bytes[1] >= 64 && bytes[1] <= 127) ||
          (bytes[0] == 198 && (bytes[1] == 18 || bytes[1] == 19)) ||
          bytes[0] >= 224;
    }
    final mappedV4 =
        bytes.take(10).every((b) => b == 0) &&
        bytes[10] == 0xff &&
        bytes[11] == 0xff;
    if (mappedV4) {
      final v4 = InternetAddress.fromRawAddress(
        Uint8List.fromList(bytes.skip(12).toList()),
      );
      return _isPrivateAddress(v4);
    }
    return bytes.every((b) => b == 0) ||
        (bytes.take(15).every((b) => b == 0) && bytes[15] == 1) ||
        (bytes[0] & 0xfe) == 0xfc ||
        (bytes[0] == 0xfe && (bytes[1] & 0xc0) == 0x80) ||
        bytes[0] == 0xff;
  }

  void _validateUrl(String value) {
    final uri = Uri.tryParse(value);
    if (uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !{'https', 'http'}.contains(uri.scheme) ||
        uri.userInfo.isNotEmpty ||
        uri.hasFragment) {
      throw FormatException('Invalid API URL: $value');
    }
    final host = uri.host.toLowerCase();
    if (host == 'localhost' ||
        host.endsWith('.localhost') ||
        host.endsWith('.local') ||
        host.endsWith('.internal')) {
      throw const FormatException(
        'Local and private network API endpoints are blocked.',
      );
    }
    final address = InternetAddress.tryParse(host);
    if (address != null && _isPrivateAddress(address)) {
      throw const FormatException(
        'Local and private network API endpoints are blocked.',
      );
    }
  }
}
