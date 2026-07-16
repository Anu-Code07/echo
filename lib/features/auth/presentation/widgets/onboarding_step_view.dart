import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/widgets/echo_text.dart';

/// Full-bleed onboarding illustration.
class OnboardingHeroArt extends StatelessWidget {
  const OnboardingHeroArt({
    super.key,
    required this.asset,
    this.animate = true,
    this.pageKey = 0,
    this.accent = EchoColors.yellow,
  });

  final String asset;
  final bool animate;
  final int pageKey;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final image = Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          asset,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          filterQuality: FilterQuality.high,
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => ColoredBox(
            color: EchoColors.heroDeep,
            child: Center(
              child: Icon(Icons.image_not_supported_outlined, color: accent.withValues(alpha: 0.5), size: 48),
            ),
          ),
        ),
      ],
    );

    if (!animate) return image;

    return image
        .animate(key: ValueKey('art-$pageKey'))
        .fadeIn(duration: 550.ms, curve: EchoMotion.smooth)
        .scale(
          begin: const Offset(1.04, 1.04),
          end: const Offset(1, 1),
          duration: 700.ms,
          curve: EchoMotion.spring,
        );
  }
}

class OnboardingStepView extends StatelessWidget {
  const OnboardingStepView({
    super.key,
    required this.artAsset,
    required this.pageIndex,
    required this.isActive,
    this.accent = EchoColors.yellow,
  });

  final String artAsset;
  final int pageIndex;
  final bool isActive;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: EchoColors.heroDeep,
      child: Stack(
        fit: StackFit.expand,
        children: [
          OnboardingHeroArt(
            asset: artAsset,
            animate: isActive,
            pageKey: pageIndex,
            accent: accent,
          ),
          Positioned(
            top: -40,
            right: -60,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.08),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingCopyBlock extends StatelessWidget {
  const OnboardingCopyBlock({
    super.key,
    required this.badge,
    required this.headline,
    required this.description,
    required this.body,
    required this.pageIndex,
    required this.isActive,
    required this.accent,
  });

  final String badge;
  final String headline;
  final String description;
  final String body;
  final int pageIndex;
  final bool isActive;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    Widget badgeChip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(EchoRadii.pill),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: EchoText(badge, variant: EchoTextVariant.caption, color: EchoColors.canvas),
    );

    if (isActive) {
      badgeChip = badgeChip.animate(key: ValueKey('b-$pageIndex')).fadeIn(delay: 100.ms).slideY(begin: 0.06, end: 0);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        badgeChip,
        const SizedBox(height: EchoSpacing.md),
        if (isActive)
          EchoText(headline, variant: EchoTextVariant.display, color: EchoColors.canvas, maxLines: 3)
              .animate(key: ValueKey('h-$pageIndex'))
              .fadeIn(delay: 160.ms)
              .slideY(begin: 0.08, end: 0, curve: EchoMotion.spring)
        else
          EchoText(headline, variant: EchoTextVariant.display, color: EchoColors.canvas, maxLines: 3),
        const SizedBox(height: EchoSpacing.sm),
        if (isActive)
          EchoText(description, variant: EchoTextVariant.body, color: EchoColors.canvas.withValues(alpha: 0.82))
              .animate(key: ValueKey('d-$pageIndex'))
              .fadeIn(delay: 220.ms)
              .slideY(begin: 0.06, end: 0)
        else
          EchoText(description, variant: EchoTextVariant.body, color: EchoColors.canvas.withValues(alpha: 0.82)),
        const SizedBox(height: EchoSpacing.sm),
        if (isActive)
          EchoText(body, variant: EchoTextVariant.caption, color: EchoColors.canvas.withValues(alpha: 0.55), maxLines: 1, overflow: TextOverflow.ellipsis)
              .animate(key: ValueKey('bd-$pageIndex'))
              .fadeIn(delay: 280.ms)
        else
          EchoText(body, variant: EchoTextVariant.caption, color: EchoColors.canvas.withValues(alpha: 0.55), maxLines: 1, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}
