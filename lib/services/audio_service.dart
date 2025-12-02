import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final AudioPlayer _sfxPlayer = AudioPlayer();
  final AudioPlayer _musicPlayer = AudioPlayer();

  bool _soundEnabled = true;
  bool _musicEnabled = true;
  double _soundVolume = 0.7;
  double _musicVolume = 0.3;

  bool get soundEnabled => _soundEnabled;
  bool get musicEnabled => _musicEnabled;
  double get soundVolume => _soundVolume;
  double get musicVolume => _musicVolume;

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
    if (!enabled) {
      _sfxPlayer.stop();
    }
  }

  void setMusicEnabled(bool enabled) {
    _musicEnabled = enabled;
    if (!enabled) {
      _musicPlayer.stop();
    } else {
      playBackgroundMusic();
    }
  }

  void setSoundVolume(double volume) {
    _soundVolume = volume;
    _sfxPlayer.setVolume(volume);
  }

  void setMusicVolume(double volume) {
    _musicVolume = volume;
    _musicPlayer.setVolume(volume);
  }

  Future<void> playClick() async {
    if (!_soundEnabled) return;
    try {
      // Recreate player for overlapping sounds or use low latency mode if needed
      // For simplicity, we just play.
      await _sfxPlayer.play(
        AssetSource('sounds/click.wav'),
        volume: _soundVolume,
      );
    } catch (e) {
      debugPrint("Audio Error (Click): $e");
    }
  }

  Future<void> playSuccess() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.play(
        AssetSource('sounds/success.wav'),
        volume: _soundVolume,
      );
    } catch (e) {
      debugPrint("Audio Error (Success): $e");
    }
  }

  Future<void> playUpgrade() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.play(
        AssetSource('sounds/upgrade.wav'),
        volume: _soundVolume,
      );
    } catch (e) {
      debugPrint("Audio Error (Upgrade): $e");
    }
  }

  Future<void> playAchievement() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.play(
        AssetSource('sounds/achievement.wav'),
        volume: _soundVolume,
      );
    } catch (e) {
      debugPrint("Audio Error (Achievement): $e");
    }
  }

  Future<void> playError() async {
    if (!_soundEnabled) return;
    try {
      await _sfxPlayer.play(
        AssetSource('sounds/error.wav'),
        volume: _soundVolume,
      );
    } catch (e) {
      debugPrint("Audio Error (Error): $e");
    }
  }

  Future<void> playBackgroundMusic() async {
    if (!_musicEnabled) return;
    // We don't have a background music file generated yet, so we skip this.
    // If you add background.mp3 later, uncomment this:
    /*
    try {
      await _musicPlayer.setReleaseMode(ReleaseMode.loop);
      await _musicPlayer.setVolume(_musicVolume);
      await _musicPlayer.play(AssetSource('sounds/background.mp3'));
    } catch (e) {
      debugPrint("Audio Error (Music): $e");
    }
    */
  }

  void dispose() {
    _sfxPlayer.dispose();
    _musicPlayer.dispose();
  }
}
