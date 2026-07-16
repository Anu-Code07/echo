import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Shared motion curves & helpers for Echo micro-interactions.
abstract final class EchoMotion {
  static const Duration fast = Duration(milliseconds: 220);
  static const Duration medium = Duration(milliseconds: 360);
  static const Duration slow = Duration(milliseconds: 520);

  static const Curve spring = Curves.easeOutBack;
  static const Curve smooth = Curves.easeOutCubic;
  static const Curve bounce = Curves.elasticOut;

  static void tap() => HapticFeedback.lightImpact();
  static void success() => HapticFeedback.mediumImpact();

  static int stagger(int index, {int base = 60}) => 80 + index * base;

  static List<Effect> fadeUp({int delay = 0, double dy = 18}) => [
        FadeEffect(duration: medium, delay: Duration(milliseconds: delay), curve: smooth),
        SlideEffect(begin: Offset(0, dy / 100), end: Offset.zero, duration: medium, delay: Duration(milliseconds: delay), curve: spring),
      ];

  static List<Effect> scaleIn({int delay = 0}) => [
        FadeEffect(duration: medium, delay: Duration(milliseconds: delay)),
        ScaleEffect(begin: const Offset(0.92, 0.92), end: const Offset(1, 1), duration: medium, delay: Duration(milliseconds: delay), curve: spring),
      ];

  static List<Effect> popIn({int delay = 0}) => [
        FadeEffect(duration: fast, delay: Duration(milliseconds: delay)),
        ScaleEffect(begin: const Offset(0.85, 0.85), end: const Offset(1, 1), duration: slow, delay: Duration(milliseconds: delay), curve: bounce),
      ];
}

/// Pressable scale micro-interaction wrapper.
class EchoPressable extends StatefulWidget {
  const EchoPressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.96,
    this.haptic = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final bool haptic;

  @override
  State<EchoPressable> createState() => _EchoPressableState();
}

class _EchoPressableState extends State<EchoPressable> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: EchoMotion.fast);
    _scale = Tween<double>(begin: 1, end: widget.scale).animate(CurvedAnimation(parent: _controller, curve: EchoMotion.spring));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) => _controller.forward();
  void _up(TapUpDetails _) => _controller.reverse();
  void _cancel() => _controller.reverse();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.onTap == null ? null : _down,
      onTapUp: widget.onTap == null ? null : _up,
      onTapCancel: widget.onTap == null ? null : _cancel,
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) EchoMotion.tap();
              widget.onTap!();
            },
      child: ScaleTransition(scale: _scale, child: widget.child),
    );
  }
}

/// Floating ambient orb for playful backgrounds.
class EchoFloatingOrb extends StatelessWidget {
  const EchoFloatingOrb({
    super.key,
    required this.color,
    required this.size,
    this.top,
    this.left,
    this.right,
    this.bottom,
    this.delay = 0,
  });

  final Color color;
  final double size;
  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final int delay;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      )
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .fadeIn(duration: 600.ms, delay: delay.ms)
          .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.08, 1.08), duration: (2200 + delay).ms, curve: Curves.easeInOut)
          .then()
          .moveY(begin: -6, end: 6, duration: (2800 + delay).ms, curve: Curves.easeInOut),
    );
  }
}
