import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppUpdateInfo {
  final String currentVersion,
      latestVersion,
      minimumSupportedVersion,
      releaseNotes;
  final Uri? downloadUri, releaseNotesUri;
  final bool updateAvailable, updateRequired;

  const AppUpdateInfo({
    required this.currentVersion,
    required this.latestVersion,
    required this.minimumSupportedVersion,
    required this.releaseNotes,
    required this.downloadUri,
    required this.releaseNotesUri,
    required this.updateAvailable,
    required this.updateRequired,
  });
}

class AppUpdateService {
  static const feedUrl =
      'https://raw.githubusercontent.com/imrabo/connectors/main/app-version.json';

  final Dio dio;
  const AppUpdateService({required this.dio});

  Future<AppUpdateInfo> check() async {
    final response = await dio.get<dynamic>(feedUrl);
    if (response.data is! Map) {
      throw const FormatException('App update feed must be a JSON object.');
    }
    final json = Map<String, dynamic>.from(response.data as Map);
    if (json['schemaVersion'] != 1 || json['appId'] != 'imrabo') {
      throw const FormatException('Unsupported app update feed.');
    }

    final package = await PackageInfo.fromPlatform();
    final current = package.version;
    final latest = json['latestVersion']?.toString() ?? '';
    final minimum = json['minimumSupportedVersion']?.toString() ?? '0.0.0';
    if (!_validVersion(latest) || !_validVersion(minimum)) {
      throw const FormatException(
        'App update feed contains an invalid semantic version.',
      );
    }

    return AppUpdateInfo(
      currentVersion: current,
      latestVersion: latest,
      minimumSupportedVersion: minimum,
      releaseNotes: json['releaseNotes']?.toString() ?? '',
      downloadUri: _httpsUri(json['downloadUrl']),
      releaseNotesUri: _httpsUri(json['releaseNotesUrl']),
      updateAvailable: _compare(latest, current) > 0,
      updateRequired: _compare(minimum, current) > 0,
    );
  }

  Uri? _httpsUri(dynamic value) {
    if (value is! String || value.trim().isEmpty) return null;
    final uri = Uri.tryParse(value.trim());
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
        ? uri
        : null;
  }

  bool _validVersion(String value) =>
      RegExp(r'^\d+\.\d+\.\d+(?:[-+][0-9A-Za-z.-]+)?$').hasMatch(value);

  int _compare(String a, String b) {
    List<int> parts(String value) => value
        .split(RegExp(r'[-+]'))
        .first
        .split('.')
        .map(int.parse)
        .toList(growable: false);
    final left = parts(a);
    final right = parts(b);
    for (var i = 0; i < 3; i++) {
      final difference = left[i].compareTo(right[i]);
      if (difference != 0) return difference;
    }
    return 0;
  }
}
