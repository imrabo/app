import 'package:speech_to_text/speech_to_text.dart';

abstract interface class SpeechToTextService {
  Future<void> initialize();

  Future<bool> requestPermission();

  Future<void> startListening({
    String? locale,
    Duration? listenFor,
    Duration? pauseFor,
    required void Function(String text, bool isFinal) onResult,
  });

  Future<void> stopListening();

  Future<void> cancelListening();

  bool get isListening;

  Future<List<String>> getAvailableLocales();

  Future<void> dispose();
}

class AppSpeechToTextService implements SpeechToTextService {
  final SpeechToText _speech = SpeechToText();

  @override
  Future<void> initialize() async {
    await _speech.initialize();
  }

  @override
  Future<bool> requestPermission() async {
    return _speech.hasPermission;
  }

  @override
  Future<void> startListening({
    String? locale,
    Duration? listenFor,
    Duration? pauseFor,
    required void Function(String text, bool isFinal) onResult,
  }) async {
    await _speech.listen(
      // ignore: deprecated_member_use
      localeId: locale,
      // ignore: deprecated_member_use
      listenFor: listenFor,
      // ignore: deprecated_member_use
      pauseFor: pauseFor,
      onResult: (result) {
        onResult(result.recognizedWords, result.finalResult);
      },
    );
  }

  @override
  Future<void> stopListening() {
    return _speech.stop();
  }

  @override
  Future<void> cancelListening() {
    return _speech.cancel();
  }

  @override
  bool get isListening => _speech.isListening;

  @override
  Future<List<String>> getAvailableLocales() async {
    final locales = await _speech.locales();

    return locales.map((locale) => locale.localeId).toList(growable: false);
  }

  @override
  Future<void> dispose() async {
    await _speech.cancel();
  }
}
