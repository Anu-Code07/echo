import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../motion/echo_motion.dart';
import '../theme/echo_colors.dart';
import '../theme/echo_radii.dart';
import '../theme/echo_shadows.dart';
import '../theme/echo_spacing.dart';

class EchoScreen extends StatelessWidget {
  const EchoScreen({
    super.key,
    required this.child,
    this.backgroundColor = EchoColors.canvas,
    this.padding,
    this.safeArea = true,
  });

  final Widget child;
  final Color backgroundColor;
  final EdgeInsetsGeometry? padding;
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    Widget body = Padding(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: EchoSpacing.screenH),
      child: child,
    );
    if (safeArea) body = SafeArea(child: body);
    return Scaffold(backgroundColor: backgroundColor, body: body);
  }
}

class EchoCard extends StatelessWidget {
  const EchoCard({
    super.key,
    required this.child,
    this.tone = EchoTone.canvas,
    this.padding = const EdgeInsets.all(EchoSpacing.lg),
    this.borderRadius = EchoRadii.card,
    this.onTap,
    this.height,
    this.animateIndex,
  });

  final Widget child;
  final EchoTone tone;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final double? height;
  final int? animateIndex;

  @override
  Widget build(BuildContext context) {
    final card = EchoPressable(
      onTap: onTap,
      child: Container(
        height: height,
        padding: padding,
        decoration: BoxDecoration(
          color: EchoColors.toneBackground(tone),
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: tone == EchoTone.canvas ? EchoShadows.card : EchoShadows.soft,
        ),
        child: child,
      ),
    );

    if (animateIndex == null) return card;

    return card
        .animate()
        .fadeIn(duration: EchoMotion.medium, delay: EchoMotion.stagger(animateIndex!).ms)
        .slideY(begin: 0.12, end: 0, duration: EchoMotion.medium, delay: EchoMotion.stagger(animateIndex!).ms, curve: EchoMotion.spring)
        .scale(begin: const Offset(0.96, 0.96), end: const Offset(1, 1), duration: EchoMotion.medium, delay: EchoMotion.stagger(animateIndex!).ms, curve: EchoMotion.spring);
  }
}
