import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/animation_utils.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ Listen to auth state changes directly
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Debug logs
        if (snapshot.hasData) {
          debugPrint('🔄 Auth event: ${snapshot.data?.event}');
          debugPrint('👤 User: ${snapshot.data?.session?.user?.email}');
        }

        // Loading state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Authenticating...'),
                ],
              ),
            ),
          );
        }

        // Error state
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
            body: Center(
              child: Text('Error: ${snapshot.error}'),
            ),
          );
        }

        // Get user from session
        final user = snapshot.data?.session?.user;

        // Not logged in
        if (user == null) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.login, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Please log in',
                    style: TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      // You can add navigation to login here if needed
                      debugPrint('User should log in');
                    },
                    child: const Text('Go to Login'),
                  ),
                ],
              ),
            ),
          );
        }

        // ✅ Logged in - show dashboard
        return Scaffold(
          appBar: AppBar(
            title: const Text('Homequestoria'),
            centerTitle: true,
            elevation: 0,
            actions: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Center(
                  child: Text(
                    user.email ?? 'User',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // ========================================================================
                  // WELCOME SECTION
                  // ========================================================================

                  ScalePulseAnimation(
                    duration: const Duration(seconds: 2),
                    minScale: 0.98,
                    maxScale: 1.02,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.green.shade100,
                                borderRadius: BorderRadius.circular(50),
                              ),
                              child: const Center(
                                child: Text('✅',
                                    style: TextStyle(fontSize: 60)),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Welcome back, Adventurer!',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              user.email ?? 'User',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Level 12 • 5,420 XP',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ========================================================================
                  // STATS SECTION
                  // ========================================================================

                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: '⭐',
                          label: 'Quests Done',
                          value: '42',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          icon: '💰',
                          label: 'Gold',
                          value: '1,250',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: '🎯',
                          label: 'Skills',
                          value: '8',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          icon: '👹',
                          label: 'Boss HP',
                          value: '42%',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ========================================================================
                  // ACTIVE QUESTS
                  // ========================================================================

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Active Quests',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _buildQuestCard(
                    icon: '🧹',
                    title: 'Clean the Living Room',
                    xpReward: 100,
                    difficulty: 2,
                  ),
                  const SizedBox(height: 12),
                  _buildQuestCard(
                    icon: '🍳',
                    title: 'Cook Dinner',
                    xpReward: 150,
                    difficulty: 3,
                  ),
                  const SizedBox(height: 12),
                  _buildQuestCard(
                    icon: '🧺',
                    title: 'Do the Laundry',
                    xpReward: 80,
                    difficulty: 1,
                  ),
                  const SizedBox(height: 24),

                  // ========================================================================
                  // ACTION BUTTONS
                  // ========================================================================

                  Row(
                    children: [
                      Expanded(
                        child: _buildActionButton(
                          icon: '⚔️',
                          label: 'Boss',
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionButton(
                          icon: '🎯',
                          label: 'Skills',
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildActionButton(
                          icon: '👨‍👩‍👧‍👦',
                          label: 'Family',
                          onTap: () {},
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ========================================================================
                  // SUCCESS MESSAGE
                  // ========================================================================

                  Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text(
                            '✅ Successfully Authenticated!',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.green,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'User: ${user.email}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'ID: ${user.id}',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required String icon,
    required String label,
    required String value,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              icon,
              style: const TextStyle(fontSize: 36),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestCard({
    required String icon,
    required String title,
    required int xpReward,
    required int difficulty,
  }) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 50,
          decoration: BoxDecoration(
            color: Colors.blue.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(icon, style: const TextStyle(fontSize: 28)),
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.yellow.shade100,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '$xpReward XP',
                style: const TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: List.generate(
                difficulty,
                (index) => const Padding(
                  padding: EdgeInsets.only(right: 2),
                  child: Text('⭐', style: TextStyle(fontSize: 12)),
                ),
              ),
            ),
          ],
        ),
        trailing: ElevatedButton(
          onPressed: () {},
          child: const Text('Complete'),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return BounceAnimation(
      duration: const Duration(milliseconds: 800),
      displacement: 5,
      child: GestureDetector(
        onTap: onTap,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Text(icon, style: const TextStyle(fontSize: 36)),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
