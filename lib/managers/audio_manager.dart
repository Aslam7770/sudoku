import 'package:audioplayers/audioplayers.dart';

class AudioManager {
  bool _soundEnabled = true;
  final Map<String, AudioPlayer> _players = {};

  bool get soundEnabled => _soundEnabled;

  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  /// Preload only essential audio elements (e.g., tap for instant feedback)
  void initEssential() {
    _getOrCreatePlayer('tap');
  }

  AudioPlayer _getOrCreatePlayer(String name) {
    var p = _players[name];
    if (p == null) {
      p = AudioPlayer();
      String fileName = name;
      if (name == 'win') fileName = 'complete';
      if (name == 'fail') fileName = 'error';
      p.setSource(AssetSource('audio/$fileName.wav'));
      _players[name] = p;
    }
    return p;
  }

  void playSound(String name) {
    if (!_soundEnabled) return;
    try {
      final player = _getOrCreatePlayer(name);
      player.seek(Duration.zero);
      player.resume();
    } catch (_) {
      // Fail silently if device has playback issues
    }
  }

  void dispose() {
    for (final player in _players.values) {
      player.dispose();
    }
    _players.clear();
  }
}
