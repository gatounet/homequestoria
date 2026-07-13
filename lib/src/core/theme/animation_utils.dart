import 'package:flutter/material.dart';

// ============================================================================
// ANIMATION CURVES & DURATIONS
// ============================================================================

class AnimationConfig {
  // Standard durations
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration verySlow = Duration(milliseconds: 1000);

  // Curves
  static const Curve easeInOutCubic = Cubic(0.645, 0.045, 0.355, 1);
  static const Curve easeOutElastic = Cubic(0.175, 0.885, 0.32, 1.275);
  static const Curve easeOutBack = Cubic(0.175, 0.885, 0.32, 1.275);
  static const Curve bounceOut = Cubic(0.68, -0.55, 0.265, 1.55);
}

// ============================================================================
// PAGE TRANSITIONS
// ============================================================================

/// Slide transition from bottom
class SlideFromBottomPageRoute<T> extends PageRoute<T> {

  SlideFromBottomPageRoute({required this.page});
  final Widget page;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 400);

  @override
  bool get opaque => false;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation) => SlideTransition(
      position: animation.drive(
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
      ),
      child: page,
    );

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) => child;
}

/// Fade transition
class FadePageRoute<T> extends PageRoute<T> {

  FadePageRoute({required this.page});
  final Widget page;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 300);

  @override
  bool get opaque => false;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation) => FadeTransition(opacity: animation, child: page);

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) => child;
}

/// Scale transition
class ScalePageRoute<T> extends PageRoute<T> {

  ScalePageRoute({required this.page});
  final Widget page;

  @override
  Color? get barrierColor => Colors.black26;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 400);

  @override
  bool get opaque => false;

  @override
  Widget buildPage(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation) => ScaleTransition(
      scale: animation.drive(
        Tween<double>(begin: 0.9, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutBack)),
      ),
      child: page,
    );

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) => child;
}

// ============================================================================
// REUSABLE ANIMATIONS
// ============================================================================

/// Pulse animation widget
class PulseAnimation extends StatefulWidget {

  const PulseAnimation({
    required this.child,
    this.duration = const Duration(milliseconds: 1000),
    this.minOpacity = 0.5,
    this.maxOpacity = 1.0,
    super.key,
  });
  final Widget child;
  final Duration duration;
  final double minOpacity;
  final double maxOpacity;

  @override
  State<PulseAnimation> createState() => _PulseAnimationState();
}

class _PulseAnimationState extends State<PulseAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: widget.minOpacity,
      end: widget.maxOpacity,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(opacity: _animation, child: widget.child);
}

/// Bounce animation widget
class BounceAnimation extends StatefulWidget {

  const BounceAnimation({
    required this.child,
    this.duration = const Duration(milliseconds: 600),
    this.displacement = 10.0,
    super.key,
  });
  final Widget child;
  final Duration duration;
  final double displacement;

  @override
  State<BounceAnimation> createState() => _BounceAnimationState();
}

class _BounceAnimationState extends State<BounceAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<Offset>(
      begin: Offset.zero,
      end: Offset(0, -widget.displacement / 100),
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SlideTransition(position: _animation, child: widget.child);
}

/// Rotate animation widget
class RotateAnimation extends StatefulWidget {

  const RotateAnimation({
    required this.child,
    this.duration = const Duration(seconds: 2),
    this.turns = 1.0,
    super.key,
  });
  final Widget child;
  final Duration duration;
  final double turns;

  @override
  State<RotateAnimation> createState() => _RotateAnimationState();
}

class _RotateAnimationState extends State<RotateAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..repeat();

    _animation =
        Tween<double>(begin: 0, end: widget.turns).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(turns: _animation, child: widget.child);
}

/// Scale pulse animation widget
class ScalePulseAnimation extends StatefulWidget {

  const ScalePulseAnimation({
    required this.child,
    this.duration = const Duration(milliseconds: 800),
    this.minScale = 0.95,
    this.maxScale = 1.05,
    super.key,
  });
  final Widget child;
  final Duration duration;
  final double minScale;
  final double maxScale;

  @override
  State<ScalePulseAnimation> createState() => _ScalePulseAnimationState();
}

class _ScalePulseAnimationState extends State<ScalePulseAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(
      begin: widget.minScale,
      end: widget.maxScale,
    ).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(scale: _animation, child: widget.child);
}

// ============================================================================
// ANIMATION BUILDERS
// ============================================================================

/// Show animated reward popup
Future<void> showRewardAnimation(
  BuildContext context, {
  required String title,
  required String icon,
  required String amount,
  required Color color,
}) async {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => RewardAnimationDialog(
      title: title,
      icon: icon,
      amount: amount,
      color: color,
    ),
  );

  // Auto close after 2 seconds
  await Future.delayed(const Duration(seconds: 2));
  if (context.mounted) Navigator.pop(context);
}

/// Reward animation dialog widget
class RewardAnimationDialog extends StatefulWidget {

  const RewardAnimationDialog({
    required this.title,
    required this.icon,
    required this.amount,
    required this.color,
    super.key,
  });
  final String title;
  final String icon;
  final String amount;
  final Color color;

  @override
  State<RewardAnimationDialog> createState() => _RewardAnimationDialogState();
}

class _RewardAnimationDialogState extends State<RewardAnimationDialog>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _opacityController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _opacityController = AnimationController(
      duration: const Duration(milliseconds: 1800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _opacityAnimation = Tween<double>(begin: 1, end: 0).animate(
      CurvedAnimation(parent: _opacityController, curve: Curves.easeInQuad),
    );

    _scaleController.forward();
    _opacityController.forward();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _opacityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _opacityAnimation,
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: widget.color.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: widget.color.withOpacity(0.5),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.icon,
                  style: const TextStyle(fontSize: 80),
                ),
                const SizedBox(height: 16),
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.amount,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
}
