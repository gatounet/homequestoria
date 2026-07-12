import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdvancedBossScreen extends ConsumerStatefulWidget {
  final String familyId;

  const AdvancedBossScreen({
    required this.familyId,
    super.key,
  });

  @override
  ConsumerState<AdvancedBossScreen> createState() => _AdvancedBossScreenState();
}

class _AdvancedBossScreenState extends ConsumerState<AdvancedBossScreen>
    with TickerProviderStateMixin {
  late AnimationController _bossHealthAnimationController;
  late AnimationController _attackAnimationController;
  int _selectedAttackType = 0; // 0: Basic, 1: Skill, 2: Combo

  @override
  void initState() {
    super.initState();
    _bossHealthAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _attackAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _bossHealthAnimationController.dispose();
    _attackAnimationController.dispose();
    super.dispose();
  }

  void _performAttack(int attackType) async {
    // Calculate damage based on attack type
    int damage = 0;
    String attackName = '';

    switch (attackType) {
      case 0: // Basic
        damage = 10 + (DateTime.now().millisecondsSinceEpoch % 10);
        attackName = 'Basic Attack';
        break;
      case 1: // Skill
        damage = 25 + (DateTime.now().millisecondsSinceEpoch % 15);
        attackName = 'Skill Attack';
        break;
      case 2: // Combo
        damage = 50 + (DateTime.now().millisecondsSinceEpoch % 20);
        attackName = 'Combo Attack';
        break;
    }

    // Animate attack
    _attackAnimationController.forward(from: 0.0);

    // Show damage popup
    if (mounted) {
      _showDamagePopup(damage, attackName);
    }

    // TODO: Call BossService.dealDamage()
  }

  void _showDamagePopup(int damage, String attackName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(attackName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Damage dealt:'),
            Text(
              '$damage',
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Boss Battle'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Boss Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // Boss Icon
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: Colors.red.shade100,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Center(
                        child: Text('👹', style: TextStyle(fontSize: 80)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Boss Name
                    const Text(
                      'The Chaos Goblin',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Boss Health Bar
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Health',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: 0.75, // TODO: Get from boss state
                            minHeight: 24,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation(
                              Colors.red.shade500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          '750 / 1000 HP',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Family Damage Stats
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Family Damage',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // TODO: List top damagers
                    ListTile(
                      leading: const CircleAvatar(
                        child: Text('👤'),
                      ),
                      title: const Text('Player 1'),
                      subtitle: const Text('250 damage'),
                      trailing: const Text('🥇'),
                    ),
                    ListTile(
                      leading: const CircleAvatar(
                        child: Text('👤'),
                      ),
                      title: const Text('Player 2'),
                      subtitle: const Text('150 damage'),
                      trailing: const Text('🥈'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Attack Types
            Text(
              'Choose Your Attack',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),

            // Attack Buttons
            Column(
              children: [
                // Basic Attack
                _buildAttackButton(
                  index: 0,
                  icon: '⚔️',
                  name: 'Basic Attack',
                  damage: '10-20',
                  cooldown: 'Ready',
                  onTap: () => _performAttack(0),
                ),
                const SizedBox(height: 12),

                // Skill Attack
                _buildAttackButton(
                  index: 1,
                  icon: '✨',
                  name: 'Skill Attack',
                  damage: '25-40',
                  cooldown: '10s',
                  onTap: () => _performAttack(1),
                  enabled: true, // TODO: Check cooldown
                ),
                const SizedBox(height: 12),

                // Combo Attack
                _buildAttackButton(
                  index: 2,
                  icon: '💥',
                  name: 'Combo Attack',
                  damage: '50-70',
                  cooldown: '30s',
                  onTap: () => _performAttack(2),
                  enabled: false, // TODO: Check cooldown
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Battle Log
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Battle Log',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 150,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: ListView(
                        reverse: true,
                        children: const [
                          Text('You dealt 35 damage!'),
                          Text('Boss attacked for 15 damage'),
                          Text('You dealt 28 damage!'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttackButton({
    required int index,
    required String icon,
    required String name,
    required String damage,
    required String cooldown,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    final isSelected = _selectedAttackType == index;

    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Card(
        color: isSelected ? Colors.blue.shade100 : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Text(
                icon,
                style: const TextStyle(fontSize: 32),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Damage: $damage',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    cooldown,
                    style: TextStyle(
                      fontSize: 12,
                      color: enabled ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ElevatedButton(
                    onPressed: enabled ? onTap : null,
                    child: const Text('Attack'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
