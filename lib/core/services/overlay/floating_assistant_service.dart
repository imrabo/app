import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class FloatingAssistantService {
  static const MethodChannel _channel = MethodChannel(
    'imrabo/floating_assistant',
  );
  bool get isSupported => defaultTargetPlatform == TargetPlatform.android;
  Future<bool> canDrawOverlays() async {
    if (!isSupported) return false;
    return await _channel.invokeMethod<bool>('canDrawOverlays') ?? false;
  }

  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    return await _channel.invokeMethod<bool>('requestPermission') ?? false;
  }

  Future<void> show() async {
    if (!isSupported) {
      throw UnsupportedError(
        'The system-wide floating assistant is currently Android-only.',
      );
    }
    await _channel.invokeMethod<bool>('show');
  }

  Future<void> hide() async {
    if (!isSupported) return;
    await _channel.invokeMethod<bool>('hide');
  }
}
