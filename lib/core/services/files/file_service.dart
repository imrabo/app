import 'dart:io';

import 'package:file_picker/file_picker.dart';

abstract interface class FileService {
  Future<bool> exists(String path);

  Future<String?> readText(String path);

  Future<List<int>> readBytes(String path);

  Future<void> writeText(String path, String content);

  Future<void> writeBytes(String path, List<int> bytes);

  Future<void> delete(String path);

  Future<List<String>> listDirectory(String path);

  Future<String?> pickFile({List<String>? allowedExtensions});

  Future<String?> saveFile({
    String? suggestedName,
    List<String>? allowedExtensions,
  });
}

class AppFileService implements FileService {
  @override
  Future<bool> exists(String path) {
    return File(path).exists();
  }

  @override
  Future<String?> readText(String path) async {
    final file = File(path);

    if (!await file.exists()) {
      return null;
    }

    return file.readAsString();
  }

  @override
  Future<List<int>> readBytes(String path) {
    return File(path).readAsBytes();
  }

  @override
  Future<void> writeText(String path, String content) async {
    await File(path).writeAsString(content);
  }

  @override
  Future<void> writeBytes(String path, List<int> bytes) async {
    await File(path).writeAsBytes(bytes);
  }

  @override
  Future<void> delete(String path) async {
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<List<String>> listDirectory(String path) async {
    final directory = Directory(path);

    if (!await directory.exists()) {
      return const [];
    }

    final entities = await directory.list().toList();

    return entities.map((entity) => entity.path).toList(growable: false);
  }

  @override
  Future<String?> pickFile({List<String>? allowedExtensions}) async {
    final result = await FilePicker.platform.pickFiles(
      type: allowedExtensions == null ? FileType.any : FileType.custom,
      allowedExtensions: allowedExtensions,
    );

    return result?.files.single.path;
  }

  @override
  Future<String?> saveFile({
    String? suggestedName,
    List<String>? allowedExtensions,
  }) async {
    return FilePicker.platform.saveFile(
      dialogTitle: 'Save file',
      fileName: suggestedName,
      type: allowedExtensions == null ? FileType.any : FileType.custom,
      allowedExtensions: allowedExtensions,
    );
  }
}
