import 'package:imrabo/core/services/files/file_service.dart';

class FilesCapability {
  final FileService service;

  const FilesCapability({required this.service});

  Future<bool> exists(String path) => service.exists(path);

  Future<String?> readText(String path) => service.readText(path);

  Future<void> writeText(String path, String content) =>
      service.writeText(path, content);

  Future<List<int>> readBytes(String path) => service.readBytes(path);

  Future<void> writeBytes(String path, List<int> bytes) =>
      service.writeBytes(path, bytes);

  Future<void> delete(String path) => service.delete(path);

  Future<void> copy(String source, String destination) =>
      service.copy(source, destination);

  Future<void> move(String source, String destination) =>
      service.move(source, destination);

  Future<void> rename(String path, String newName) =>
      service.rename(path, newName);

  Future<List<String>> listDirectory(String path) =>
      service.listDirectory(path);

  Future<List<String>> searchFiles(String path, String query) =>
      service.searchFiles(path, query);

  Future<String?> pickFile({List<String>? allowedExtensions}) =>
      service.pickFile(allowedExtensions: allowedExtensions);

  Future<String?> saveFile({
    String? suggestedName,
    List<String>? allowedExtensions,
  }) => service.saveFile(
    suggestedName: suggestedName,
    allowedExtensions: allowedExtensions,
  );
}
