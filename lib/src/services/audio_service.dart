import 'package:audioplayers/audioplayers.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();

  factory AudioService() {
    return _instance;
  }

  AudioService._internal();

  final AudioPlayer _audioPlayer = AudioPlayer();
  final AudioPlayer _musicPlayer = AudioPlayer();

  bool _soundEnabled = true;
  bool _musicEnabled = true;
  double _soundVolume = 0.7;
  double _musicVolume = 0.5;

  // ============================================================================
  // INITIALIZATION
  // ============================================================================

  /// Initialize audio service
  Future<void> initialize() async {
    try {
      // Set audio context
      await AudioContext().setAudioContextOptions(
        AudioContextOptions(
          duckAudio: true,
          respectSilentMode: true,
        ),
      );
      print('✅ Audio service initialized');
    } catch (e) {
      print('❌ Error initializing audio: $e');
    }
  }

  // ============================================================================
  // SOUND EFFECTS
  // ============================================================================

  /// Play button tap sound
  Future<void> playTapSound() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(
        AssetSource('sounds/tap.mp3'),
        volume: _soundVolume,
      );
    } catch (e) {
      print('⚠️ Could not play tap sound: $e');
    }
  }

  /// Play quest complete sound
  Future<void> playQuestCompleteSound() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(
        AssetSource('sounds/quest_complete.mp3'),
        volume: _soundVolume,
      );
    } catch (e) {
      print('⚠️ Could not play quest complete sound: $e');
    }
  }

  /// Play level up sound
  Future<void> playLevelUpSound() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(
        AssetSource('sounds/level_up.mp3'),
        volume: _soundVolume,
      );
    } catch (e) {
      print('⚠️ Could not play level up sound: $e');
    }
  }

  /// Play achievement unlock sound
  Future<void> playAchievementUnlockSound() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(
        AssetSource('sounds/achievement_unlock.mp3'),
        volume: _soundVolume,
      );
    } catch (e) {
      print('⚠️ Could not play achievement sound: $e');
    }
  }

  /// Play boss attack sound
  Future<void> playBossAttackSound() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(
        AssetSource('sounds/boss_attack.mp3'),
        volume: _soundVolume,
      );
    } catch (e) {
      print('⚠️ Could not play boss attack sound: $e');
    }
  }

  /// Play player attack sound
  Future<void> playPlayerAttackSound() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(
        AssetSource('sounds/player_attack.mp3'),
        volume: _soundVolume,
      );
    } catch (e) {
      print('⚠️ Could not play player attack sound: $e');
    }
  }

  /// Play coin/gold sound
  Future<void> playCoinSound() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(
        AssetSource('sounds/coin.mp3'),
        volume: _soundVolume,
      );
    } catch (e) {
      print('⚠️ Could not play coin sound: $e');
    }
  }

  /// Play XP gain sound
  Future<void> playXpSound() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(
        AssetSource('sounds/xp_gain.mp3'),
        volume: _soundVolume,
      );
    } catch (e) {
      print('⚠️ Could not play XP sound: $e');
    }
  }

  /// Play error sound
  Future<void> playErrorSound() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(
        AssetSource('sounds/error.mp3'),
        volume: _soundVolume,
      );
    } catch (e) {
      print('⚠️ Could not play error sound: $e');
    }
  }

  /// Play notification sound
  Future<void> playNotificationSound() async {
    if (!_soundEnabled) return;
    try {
      await _audioPlayer.play(
        AssetSource('sounds/notification.mp3'),
        volume: _soundVolume,
      );
    } catch (e) {
      print('⚠️ Could not play notification sound: $e');
    }
  }

  // ============================================================================
  // MUSIC
  // ============================================================================

  /// Play background music
  Future<void> playBackgroundMusic(String trackName) async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.play(
        AssetSource('music/$trackName.mp3'),
        volume: _musicVolume,
      );
    } catch (e) {
      print('⚠️ Could not play music: $e');
    }
  }

  /// Play boss battle music
  Future<void> playBossBattleMusic() async {
    if (!_musicEnabled) return;
    try {
      await _musicPlayer.play(
        AssetSource('music/boss_battle.mp3'),
        volume: _musicVolume,
      );
    } catch (e) {
      print('⚠️ Could not play boss music: $e');
    }
  }

  /// Stop music
  Future<void> stopMusic() async {
    try {
      await _musicPlayer.stop();
    } catch (e) {
      print('⚠️ Error stopping music: $e');
    }
  }

  /// Pause music
  Future<void> pauseMusic() async {
    try {
      await _musicPlayer.pause();
    } catch (e) {
      print('⚠️ Error pausing music: $e');
    }
  }

  /// Resume music
  Future<void> resumeMusic() async {
    try {
      await _musicPlayer.resume();
    } catch (e) {
      print('⚠️ Error resuming music: $e');
    }
  }

  // ============================================================================
  // VOLUME CONTROL
  // ============================================================================

  /// Set sound volume (0.0 - 1.0)
  Future<void> setSoundVolume(double volume) async {
    _soundVolume = volume.clamp(0.0, 1.0);
    await _audioPlayer.setVolume(_soundVolume);
  }

  /// Set music volume (0.0 - 1.0)
  Future<void> setMusicVolume(double volume) async {
    _musicVolume = volume.clamp(0.0, 1.0);
    await _musicPlayer.setVolume(_musicVolume);
  }

  /// Get sound volume
  double getSoundVolume() => _soundVolume;

  /// Get music volume
  double getMusicVolume() => _musicVolume;

  // ============================================================================
  // TOGGLES
  // ============================================================================

  /// Toggle sound on/off
  void toggleSound() {
    _soundEnabled = !_soundEnabled;
    print('🔊 Sound ${_soundEnabled ? 'enabled' : 'disabled'}');
  }

  /// Toggle music on/off
  void toggleMusic() async {
    _musicEnabled = !_musicEnabled;
    if (!_musicEnabled) {
      await stopMusic();
    }
    print('🎵 Music ${_musicEnabled ? 'enabled' : 'disabled'}');
  }

  /// Check if sound enabled
  bool isSoundEnabled() => _soundEnabled;

  /// Check if music enabled
  bool isMusicEnabled() => _musicEnabled;

  // ============================================================================
  // CLEANUP
  // ============================================================================

  /// Dispose audio resources
  Future<void> dispose() async {
    try {
      await _audioPlayer.dispose();
      await _musicPlayer.dispose();
      print('✅ Audio service disposed');
    } catch (e) {
      print('❌ Error disposing audio: $e');
    }
  }
}
