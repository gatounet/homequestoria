import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/audio_service.dart';

// ============================================================================
// AUDIO PROVIDERS
// ============================================================================

final audioServiceProvider = Provider<AudioService>((ref) {
  return AudioService();
});

// ============================================================================
// THEME PROVIDERS
// ============================================================================

final themeModeProvider = StateProvider<ThemeMode>((ref) {
  return ThemeMode.system;
});

/// Toggle between light and dark theme
final toggleThemeProvider = FutureProvider<void>((ref) async {
  final currentMode = ref.watch(themeModeProvider);
  
  ref.read(themeModeProvider.notifier).state = 
    currentMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
});

// ============================================================================
// ANIMATION PROVIDERS
// ============================================================================

final showRewardAnimationProvider = StateProvider<bool>((ref) => false);

final rewardDataProvider = StateProvider<Map<String, dynamic>?>((ref) => null);

/// Show reward animation
final showRewardProvider = FutureProvider.family<void, Map<String, dynamic>>(
  (ref, rewardData) async {
    ref.read(rewardDataProvider.notifier).state = rewardData;
    ref.read(showRewardAnimationProvider.notifier).state = true;
    
    // Auto hide after 2 seconds
    await Future.delayed(const Duration(seconds: 2));
    ref.read(showRewardAnimationProvider.notifier).state = false;
  },
);

// ============================================================================
// AUDIO CONTROL PROVIDERS
// ============================================================================

final soundEnabledProvider = StateProvider<bool>((ref) => true);
final musicEnabledProvider = StateProvider<bool>((ref) => true);
final soundVolumeProvider = StateProvider<double>((ref) => 0.7);
final musicVolumeProvider = StateProvider<double>((ref) => 0.5);

/// Toggle sound
final toggleSoundProvider = FutureProvider<void>((ref) async {
  ref.read(soundEnabledProvider.notifier).state = 
    !ref.read(soundEnabledProvider);
});

/// Toggle music
final toggleMusicProvider = FutureProvider<void>((ref) async {
  ref.read(musicEnabledProvider.notifier).state = 
    !ref.read(musicEnabledProvider);
  
  // Stop music if disabled
  if (!ref.read(musicEnabledProvider)) {
    final audioService = ref.read(audioServiceProvider);
    await audioService.stopMusic();
  }
});

// ============================================================================
// ANIMATION CONTROL HELPERS
// ============================================================================

/// Helper to play quest complete animation and sound
Future<void> playQuestCompleteAnimation(WidgetRef ref) async {
  final audioService = ref.read(audioServiceProvider);
  
  // Play sound
  await audioService.playQuestCompleteSound();
  
  // Show animation
  await ref.read(
    showRewardProvider({
      'title': 'Quest Complete!',
      'icon': '⭐',
      'amount': '+100 XP',
      'color': const Color(0xFFFCD34D),
    }).future,
  );
}

/// Helper to play level up animation and sound
Future<void> playLevelUpAnimation(
  WidgetRef ref, {
  required int level,
}) async {
  final audioService = ref.read(audioServiceProvider);
  
  // Play sound
  await audioService.playLevelUpSound();
  
  // Show animation
  await ref.read(
    showRewardProvider({
      'title': 'Level Up!',
      'icon': '🎉',
      'amount': 'Level $level',
      'color': const Color(0xFF818CF8),
    }).future,
  );
}

/// Helper to play achievement unlock
Future<void> playAchievementUnlock(
  WidgetRef ref, {
  required String achievementName,
}) async {
  final audioService = ref.read(audioServiceProvider);
  
  // Play sound
  await audioService.playAchievementUnlockSound();
  
  // Show animation
  await ref.read(
    showRewardProvider({
      'title': 'Achievement Unlocked!',
      'icon': '🏆',
      'amount': achievementName,
      'color': const Color(0xFFFCD34D),
    }).future,
  );
}

/// Helper to play reward animation
Future<void> playRewardAnimation(
  WidgetRef ref, {
  required String title,
  required String icon,
  required String amount,
  required Color color,
  bool playSound = true,
}) async {
  if (playSound) {
    final audioService = ref.read(audioServiceProvider);
    await audioService.playCoinSound();
  }
  
  await ref.read(
    showRewardProvider({
      'title': title,
      'icon': icon,
      'amount': amount,
      'color': color,
    }).future,
  );
}
