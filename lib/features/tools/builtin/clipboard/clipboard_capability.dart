import 'package:imrabo/core/services/clipboard/clipboard_service.dart';

class ClipboardCapability {
  final ClipboardService service;

  const ClipboardCapability({
    required this.service,
  });

  Future<void> writeText(String text) {
    return service.setText(text);
  }

  Future<String?> readText() {
    return service.getText();
  }

  Future<bool> hasText() {
    return service.hasText();
  }

  Future<void> clear() {
    return service.clear();
  }
}