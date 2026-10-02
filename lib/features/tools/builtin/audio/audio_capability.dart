import 'package:imrabo/core/services/audio/audio_service.dart';
import 'package:imrabo/core/services/audio/tts_service.dart';

class AudioCapability {
  final AudioService audioService;
  final TtsService ttsService;

  const AudioCapability({
    required this.audioService,
    required this.ttsService,
  });

  Future<void> playAudio(String source) => audioService.play(source);

  Future<void> pauseAudio() => audioService.pause();

  Future<void> resumeAudio() => audioService.resume();

  Future<void> stopAudio() => audioService.stop();

  Future<void> setVolume(double volume) => audioService.setVolume(volume);

  Future<void> speakText(
    String text, {
    String? language,
    double? rate,
    double? pitch,
    double? volume,
  }) =>
      ttsService.speak(
        text,
        language: language,
        rate: rate,
        pitch: pitch,
        volume: volume,
      );
}
