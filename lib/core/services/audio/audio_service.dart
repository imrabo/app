import 'package:audioplayers/audioplayers.dart';

abstract interface class AudioService {
  Future<void> initialize();

  Future<void> play(String source);

  Future<void> pause();

  Future<void> resume();

  Future<void> stop();

  Future<void> setVolume(double volume);

  Future<void> dispose();
}

class AppAudioService implements AudioService {
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<void> initialize() async {}

  @override
  Future<void> play(String source) async {
    await _player.play(DeviceFileSource(source));
  }

  @override
  Future<void> pause() {
    return _player.pause();
  }

  @override
  Future<void> resume() {
    return _player.resume();
  }

  @override
  Future<void> stop() {
    return _player.stop();
  }

  @override
  Future<void> setVolume(double volume) {
    return _player.setVolume(volume.clamp(0.0, 1.0));
  }

  @override
  Future<void> dispose() {
    return _player.dispose();
  }
}
