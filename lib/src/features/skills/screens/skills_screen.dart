import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SkillsScreen extends ConsumerWidget {
  const SkillsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skills = [
      {
        'name': 'Cooking',
        'icon': '🍳',
        'level': 3,
        'xp': 150,
        'xpNeeded': 300,
        'description': 'Improve cooking skills'
      },
      {
        'name': 'Cleaning',
        'icon': '🧹',
        'level': 2,
        'xp': 50,
        'xpNeeded': 200,
        'description': 'Improve cleaning skills'
      },
      {
        'name': 'Gardening',
        'icon': '🌱',
        'level': 1,
        'xp': 10,
        'xpNeeded': 100,
        'description': 'Improve gardening skills'
      },
      {
        'name': 'Organization',
        'icon': '📦',
        'level': 4,
        'xp': 250,
        'xpNeeded': 400,
        'description': 'Improve organization skills'
      },
      {
        'name': 'Creativity',
        'icon': '🎨',
        'level': 2,
        'xp': 75,
        'xpNeeded': 250,
        'description': 'Improve creativity skills'
      },
      {
        'name': 'Endurance',
        'icon': '💪',
        'level': 3,
        'xp': 200,
        'xpNeeded': 350,
        'description': 'Improve endurance'
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skills'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: skills.length,
        itemBuilder: (context, index) {
          final skill = skills[index];
          return _buildSkillCard(skill);
        },
      ),
    );
  }

  Widget _buildSkillCard(Map<String, dynamic> skill) {
    final level = skill['level'] as int;
    final xp = skill['xp'] as int;
    final xpNeeded = skill['xpNeeded'] as int;
    final progress = xp / xpNeeded;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        skill['icon'] as String,
                        style: const TextStyle(fontSize: 32),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              skill['name'] as String,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              skill['description'] as String,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Lv.$level',
                    style: TextStyle(
                      color: Colors.blue.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // XP Progress
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Experience',
                      style: TextStyle(fontSize: 12),
                    ),
                    Text(
                      '$xp / $xpNeeded',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 10,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation(
                      Colors.blue.shade400,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
