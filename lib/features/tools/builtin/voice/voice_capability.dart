import 'dart:async';
import 'package:imrabo/core/services/voice/speech_to_text_service.dart';

class VoiceCapability {
  final SpeechToTextService service;
  const VoiceCapability({required this.service});

  Future<List<String>> locales() => service.getAvailableLocales();

  Future<Map<String, dynamic>> listen({
    String? locale,
    Duration? listenFor,
    Duration? pauseFor,
  }) async {
    final completer = Completer<Map<String, dynamic>>();
    await service.startListening(
      locale: locale,
      listenFor: listenFor,
      pauseFor: pauseFor,
      onResult: (text, isFinal) {
        if (isFinal && !completer.isCompleted) {
          completer.complete({'text': text, 'isFinal': true});
        }
      },
    );
    try {
      return await completer.future.timeout(
        listenFor ?? const Duration(seconds: 30),
        onTimeout: () => {'text': '', 'isFinal': false, 'timeout': true},
      );
    } finally {
      await service.stopListening();
    }
  }

  Future<void> cancel() => service.cancelListening();
  bool get isListening => service.isListening;
}
