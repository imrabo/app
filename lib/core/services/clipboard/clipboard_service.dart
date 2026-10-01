import 'package:flutter/services.dart';

abstract interface class ClipboardService {
  Future<void> setText(String text);

  Future<String?> getText();

  Future<bool> hasText();

  Future<void> clear();
}

class AppClipboardService implements ClipboardService {
  @override
  Future<void> setText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
  }

  @override
  Future<String?> getText() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);

    return data?.text;
  }

  @override
  Future<bool> hasText() async {
    final text = await getText();
    return text != null && text.isNotEmpty;
  }

  @override
  Future<void> clear() async {
    await Clipboard.setData(const ClipboardData(text: ''));
  }
}
