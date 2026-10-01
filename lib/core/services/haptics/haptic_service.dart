import 'package:flutter/services.dart';
import 'package:vibration/vibration.dart';

abstract interface class HapticService {
  Future<void> light();

  Future<void> medium();

  Future<void> heavy();

  Future<void> selection();

  Future<void> success();

  Future<void> warning();

  Future<void> error();
}

class AppHapticService implements HapticService {
  Future<void> _vibrate(int duration) async {
    final hasVibrator = await Vibration.hasVibrator();

    if (hasVibrator == true) {
      await Vibration.vibrate(duration: duration);
    } else {
      await HapticFeedback.mediumImpact();
    }
  }

  @override
  Future<void> light() {
    return HapticFeedback.lightImpact();
  }

  @override
  Future<void> medium() {
    return HapticFeedback.mediumImpact();
  }

  @override
  Future<void> heavy() {
    return HapticFeedback.heavyImpact();
  }

  @override
  Future<void> selection() {
    return HapticFeedback.selectionClick();
  }

  @override
  Future<void> success() {
    return _vibrate(50);
  }

  @override
  Future<void> warning() {
    return _vibrate(100);
  }

  @override
  Future<void> error() {
    return _vibrate(150);
  }
}
