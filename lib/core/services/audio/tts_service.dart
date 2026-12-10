// ignore_for_file: avoid_dynamic_calls

import 'package:flutter_tts/flutter_tts.dart';

abstract interface class TtsService {
  Future<void> initialize();

  Future<void> speak(
    String text, {
    String? language,
    double? rate,
    double? pitch,
    double? volume,
  });

  Future<void> pause();

  Future<void> resume();

  Future<void> stop();

  Future<bool> isLanguageAvailable(String language);

  Future<List<String>> getLanguages();

  Future<void> dispose();
}

class FlutterTtsService implements TtsService {
  final FlutterTts _tts = FlutterTts();

  @override
  Future<void> initialize() async {
    await _tts.awaitSpeakCompletion(true);
  }

  @override
  Future<void> speak(
    String text, {
    String? language,
    double? rate,
    double? pitch,
    double? volume,
  }) async {
    if (language != null) {
      await _tts.setLanguage(language);
    }

    if (rate != null) {
      await _tts.setSpeechRate(rate);
    }

    if (pitch != null) {
      await _tts.setPitch(pitch);
    }

    if (volume != null) {
      await _tts.setVolume(volume);
    }

    await _tts.speak(text);
  }

  @override
  Future<void> pause() {
    return _tts.pause();
  }

  @override
  Future<void> resume() async {
    await _tts.speak('');
  }

  @override
  Future<void> stop() {
    return _tts.stop();
  }

  @override
  Future<bool> isLanguageAvailable(String language) async {
    final result = await _tts.isLanguageAvailable(language);
    return result == true;
  }

  @override
  Future<List<String>> getLanguages() async {
    final languages = await _tts.getLanguages;

    return languages.map((e) => e.toString()).toList(growable: false);
  }

  @override
  Future<void> dispose() async {
    await _tts.stop();
  }
}
