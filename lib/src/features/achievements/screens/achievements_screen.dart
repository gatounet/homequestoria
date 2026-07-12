import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  final String memberId;

  const AchievementsScreen({
    required this.memberId,
    super.key,
  });

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  bool _showUnlockedOnly = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Center(
              child: Text(
                '8 / 12', // TODO: Get from achievements
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Progress Overview
            Padding(
              padding: const EdgeInsets.all(16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Your Progress',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: 8 / 12,
                          minHeight: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('8 Unlocked'),
                          Text('${((8 / 12) * 100).toStringAsFixed(0)}%'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Filter Toggle - FIXED (removed label parameter from Switch)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Achievements',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      Switch(
                        value: _showUnlockedOnly,
                        onChanged: (value) {
                          setState(() => _showUnlockedOnly = value);
                        },
                      ),
                      Text(
                        _showUnlockedOnly ? 'Unlocked' : 'All',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Achievement Categories
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Quests Category
                  _buildAchievementCategory(
                    title: 'Quests',
                    icon: '⚔️',
                    achievements: [
                      _buildAchievement(
                        icon: '⚔️',
                        title: 'First Quest',
                        description: 'Complete your first quest',
                        unlocked: true,
                        progress: '1 / 1',
                      ),
                      _buildAchievement(
                        icon: '👑',
                        title: 'Quest Master',
                        description: 'Complete 50 quests',
                        unlocked: false,
                        progress: '15 / 50',
                      ),
                      _buildAchievement(
                        icon: '⭐',
                        title: 'Quest Legend',
                        description: 'Complete 100 quests',
                        unlocked: false,
                        progress: '15 / 100',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Level Category
                  _buildAchievementCategory(
                    title: 'Level',
                    icon: '📈',
                    achievements: [
                      _buildAchievement(
                        icon: '📈',
                        title: 'Rising Hero',
                        description: 'Reach level 5',
                        unlocked: true,
                        progress: '5 / 5',
                      ),
                      _buildAchievement(
                        icon: '🏆',
                        title: 'Legendary Hero',
                        description: 'Reach level 10',
                        unlocked: true,
                        progress: '10 / 10',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Skills Category
                  _buildAchievementCategory(
                    title: 'Skills',
                    icon: '🎯',
                    achievements: [
                      _buildAchievement(
                        icon: '🎯',
                        title: 'Skill Master',
                        description: 'Reach level 5 in any skill',
                        unlocked: true,
                        progress: '5 / 5',
                      ),
                      _buildAchievement(
                        icon: '✨',
                        title: 'Skill Legend',
                        description: 'Reach level 10 in 3 skills',
                        unlocked: false,
                        progress: '1 / 3',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Boss Category
                  _buildAchievementCategory(
                    title: 'Boss',
                    icon: '⚔️',
                    achievements: [
                      _buildAchievement(
                        icon: '⚔️',
                        title: 'Boss Slayer',
                        description: 'Deal 100 damage to boss',
                        unlocked: true,
                        progress: '100 / 100',
                      ),
                      _buildAchievement(
                        icon: '💥',
                        title: 'Boss Destroyer',
                        description: 'Deal 1000 damage to boss',
                        unlocked: false,
                        progress: '250 / 1000',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAchievementCategory({
    required String title,
    required String icon,
    required List<Widget> achievements,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              icon,
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...achievements,
      ],
    );
  }

  Widget _buildAchievement({
    required String icon,
    required String title,
    required String description,
    required bool unlocked,
    required String progress,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        color: unlocked ? null : Colors.grey.shade100,
        child: ListTile(
          leading: Container(
            width: 50,
            decoration: BoxDecoration(
              color: unlocked ? Colors.amber.shade100 : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              // FIXED: Use Opacity widget instead of opacity in TextStyle
              child: Opacity(
                opacity: unlocked ? 1.0 : 0.5,
                child: Text(
                  icon,
                  style: const TextStyle(fontSize: 24),
                ),
              ),
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: unlocked ? null : Colors.grey,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 4),
              if (!unlocked)
                LinearProgressIndicator(
                  value: 0.25, // Parse from progress
                  minHeight: 4,
                ),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (unlocked)
                const Icon(Icons.check_circle, color: Colors.amber)
              else
                Text(
                  progress,
                  style: const TextStyle(fontSize: 12),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
