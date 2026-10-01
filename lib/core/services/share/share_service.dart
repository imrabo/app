import 'package:share_plus/share_plus.dart';

abstract interface class ShareService {
  Future<void> shareText(String text, {String? subject});

  Future<void> shareFile(String path, {String? text, String? subject});

  Future<void> shareFiles(List<String> paths, {String? text, String? subject});
}

class AppShareService implements ShareService {
  @override
  Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }

  @override
  Future<void> shareFile(String path, {String? text, String? subject}) async {
    await SharePlus.instance.share(
      ShareParams(text: text, subject: subject, files: [XFile(path)]),
    );
  }

  @override
  Future<void> shareFiles(
    List<String> paths, {
    String? text,
    String? subject,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        text: text,
        subject: subject,
        files: paths.map(XFile.new).toList(),
      ),
    );
  }
}
