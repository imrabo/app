import 'dart:io';

import 'package:file_picker/file_picker.dart';

abstract interface class FileService {
  Future<bool> exists(String path);

  Future<String?> readText(String path);

  Future<List<int>> readBytes(String path);

  Future<void> writeText(String path, String content);

  Future<void> writeBytes(String path, List<int> bytes);

  Future<void> delete(String path);

  Future<void> copy(String source, String destination);

  Future<void> move(String source, String destination);

  Future<void> rename(String path, String newName);

  Future<List<String>> listDirectory(String path);

  Future<List<String>> searchFiles(String path, String query);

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
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsString(content);
  }

  @override
  Future<void> writeBytes(String path, List<int> bytes) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
  }

  @override
  Future<void> delete(String path) async {
    final file = File(path);

    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<void> copy(String source, String destination) async {
    final file = File(source);
    final target = File(destination);

    if (!await file.exists()) {
      throw FileSystemException('Source file does not exist', source);
    }

    await target.parent.create(recursive: true);
    await file.copy(destination);
  }

  @override
  Future<void> move(String source, String destination) async {
    final file = File(source);
    final target = File(destination);

    if (!await file.exists()) {
      throw FileSystemException('Source file does not exist', source);
    }

    await target.parent.create(recursive: true);
    await file.rename(destination);
  }

  @override
  Future<void> rename(String path, String newName) async {
    final file = File(path);
    final parent = file.parent.path;
    final destination = '$parent${Platform.pathSeparator}$newName';

    if (!await file.exists()) {
      throw FileSystemException('File does not exist', path);
    }

    await file.rename(destination);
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
  Future<List<String>> searchFiles(String path, String query) async {
    final directory = Directory(path);

    if (!await directory.exists()) {
      return const [];
    }

    final matches = <String>[];
    final files = await directory
        .list(recursive: true, followLinks: false)
        .toList();

    for (final entity in files) {
      final name = entity.uri.pathSegments.isNotEmpty
          ? entity.uri.pathSegments.last
          : entity.path;

      if (name.toLowerCase().contains(query.toLowerCase())) {
        matches.add(entity.path);
      }
    }

    return matches;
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
