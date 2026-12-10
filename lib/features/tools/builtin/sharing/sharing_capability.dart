import 'package:imrabo/core/services/share/share_service.dart';

class SharingCapability {
  final ShareService service;
  const SharingCapability({required this.service});
  Future<void> shareText(String text, {String? subject}) =>
      service.shareText(text, subject: subject);
  Future<void> shareFile(String path, {String? text, String? subject}) =>
      service.shareFile(path, text: text, subject: subject);
  Future<void> shareFiles(
    List<String> paths, {
    String? text,
    String? subject,
  }) => service.shareFiles(paths, text: text, subject: subject);
}
