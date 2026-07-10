// lib/src/features/rewards/widgets/animated_widgets.dart
// Cartoon-style animated widgets for rewards, boss, and skills

import 'package:flutter/material.dart';

// ============================================================================
// REWARD POPUP ANIMATION
// ============================================================================

class RewardPopupAnimation extends StatefulWidget {
  final int xpAmount;
  final int goldAmount;
  final VoidCallback? onComplete;

  const RewardPopupAnimation({
    super.key,
    required this.xpAmount,
    required this.goldAmount,
    this.onComplete,
  });

  @override
  State<RewardPopupAnimation> createState() => _RewardPopupAnimationState();
}

class _RewardPopupAnimationState extends State<RewardPopupAnimation>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _floatController;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _floatAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Scale animation (pop effect)
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
        );

    // Float animation
    _floatController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _floatAnimation = Tween<Offset>(
      begin: const Offset(0, 0),
      end: const Offset(0, -100),
    ).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeOut),
    );

    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeOut),
    );

    // Start animations
    _scaleController.forward().then((_) {
      _floatController.forward().then((_) {
        widget.onComplete?.call();
      });
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: SlideTransition(
        position: _floatAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              // XP Popup
              _RewardBubble(
                icon: '✨',
                amount: widget.xpAmount,
                label: 'XP',
                color: Colors.amber,
                delay: const Duration(milliseconds: 100),
              ),
              const SizedBox(height: 16),
              // Gold Popup
              _RewardBubble(
                icon: '🪙',
                amount: widget.goldAmount,
                label: 'Or',
                color: Colors.orange,
                delay: const Duration(milliseconds: 200),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RewardBubble extends StatefulWidget {
  final String icon;
  final int amount;
  final String label;
  final Color color;
  final Duration delay;

  const _RewardBubble({
    required this.icon,
    required this.amount,
    required this.label,
    required this.color,
    required this.delay,
  });

  @override
  State<_RewardBubble> createState() => _RewardBubbleState();
}

class _RewardBubbleState extends State<_RewardBubble>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    Future.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnim,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [widget.color.withAlpha(200), widget.color],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: widget.color.withAlpha(128),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(
              '+${widget.amount} ${widget.label}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// BOSS HP BAR WITH ANIMATION
// ============================================================================

class BossHpBar extends StatefulWidget {
  final double currentHp;
  final double maxHp;
  final bool showAnimation;

  const BossHpBar({
    super.key,
    required this.currentHp,
    required this.maxHp,
    this.showAnimation = true,
  });

  @override
  State<BossHpBar> createState() => _BossHpBarState();
}

class _BossHpBarState extends State<BossHpBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _hpAnimation;
  double _prevHp = 0;

  @override
  void initState() {
    super.initState();
    _prevHp = widget.currentHp;
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(BossHpBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.currentHp != oldWidget.currentHp && widget.showAnimation) {
      _prevHp = oldWidget.currentHp;
      _hpAnimation = Tween<double>(
        begin: _prevHp / widget.maxHp,
        end: widget.currentHp / widget.maxHp,
      ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getHpColor(double percent) {
    if (percent > 0.5) return Colors.green;
    if (percent > 0.2) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final percent = widget.currentHp / widget.maxHp;
    final hpColor = _getHpColor(percent);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '🐉 Santé du Boss',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              '${widget.currentHp.toStringAsFixed(0)}/${widget.maxHp.toStringAsFixed(0)} HP',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: hpColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            children: [
              // Background
              Container(
                height: 32,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              // HP Bar with animation
              if (widget.showAnimation && _hpAnimation.value > 0)
                AnimatedBuilder(
                  animation: _hpAnimation,
                  builder: (context, child) {
                    return Container(
                      height: 32,
                      width: MediaQuery.of(context).size.width * 0.7 * _hpAnimation.value,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [hpColor.withAlpha(200), hpColor],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    );
                  },
                )
              else
                Container(
                  height: 32,
                  width: MediaQuery.of(context).size.width * 0.7 * percent,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [hpColor.withAlpha(200), hpColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              // Shimmer effect
              if (percent > 0)
                ShaderMask(
                  shaderCallback: (bounds) {
                    return LinearGradient(
                      colors: [
                        Colors.white.withAlpha(0),
                        Colors.white.withAlpha(76),
                        Colors.white.withAlpha(0),
                      ],
                      stops: const [0.0, 0.5, 1.0],
                    ).createShader(bounds);
                  },
                  child: Container(
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// SKILL CARD WITH PROGRESS
// ============================================================================

class SkillProgressCard extends StatelessWidget {
  final String skillName;
  final String skillIcon;
  final int level;
  final double progressPercent;

  const SkillProgressCard({
    super.key,
    required this.skillName,
    required this.skillIcon,
    required this.level,
    required this.progressPercent,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Text(skillIcon, style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          skillName,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          'Niveau $level',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
                Text(
                  '⭐',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progressPercent,
                minHeight: 8,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.blue.withAlpha(200),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(progressPercent * 100).toStringAsFixed(0)}% vers le prochain niveau',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// LEVEL UP CELEBRATION ANIMATION
// ============================================================================

class LevelUpCelebration extends StatefulWidget {
  final int newLevel;
  final VoidCallback? onComplete;

  const LevelUpCelebration({
    super.key,
    required this.newLevel,
    this.onComplete,
  });

  @override
  State<LevelUpCelebration> createState() => _LevelUpCelebrationState();
}

class _LevelUpCelebrationState extends State<LevelUpCelebration>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _rotateController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotateAnimation;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _rotateController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    _rotateAnimation =
        Tween<double>(begin: 0.0, end: 2.0).animate(_rotateController);

    _scaleController.forward().then((_) {
      Future.delayed(const Duration(seconds: 2), () {
        widget.onComplete?.call();
      });
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _rotateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Rotating stars
            RotationTransition(
              turns: _rotateAnimation,
              child: const Text(
                '⭐',
                style: TextStyle(fontSize: 64),
              ),
            ),
            const SizedBox(height: 16),
            // Level up text
            Text(
              'NOUVEAU NIVEAU',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Niveau ${widget.newLevel}',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
            ),
            const SizedBox(height: 24),
            // Celebration text
            const Text(
              '🎉 Bravo! Tu deviens plus puissant! 🎉',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// XP PROGRESS INDICATOR
// ============================================================================

class XpProgressIndicator extends StatelessWidget {
  final int currentXp;
  final int nextLevelXp;
  final int level;

  const XpProgressIndicator({
    super.key,
    required this.currentXp,
    required this.nextLevelXp,
    required this.level,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (currentXp / nextLevelXp).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Niveau $level',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              '$currentXp/$nextLevelXp XP',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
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
            valueColor: AlwaysStoppedAnimation<Color>(
              progress > 0.9 ? Colors.amber : Colors.blue,
            ),
          ),
        ),
      ],
    );
  }
}
