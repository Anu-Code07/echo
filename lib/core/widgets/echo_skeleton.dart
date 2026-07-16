import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/echo_colors.dart';
import '../theme/echo_radii.dart';
import '../theme/echo_spacing.dart';

/// Shimmer skeleton primitives for Echo loading states.
abstract final class EchoSkeleton {
  static Widget box({
    required double width,
    required double height,
    double borderRadius = EchoRadii.lg,
  }) {
    return Shimmer.fromColors(
      baseColor: EchoColors.line.withValues(alpha: 0.85),
      highlightColor: EchoColors.canvas,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: EchoColors.line,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }

  static Widget circle({required double size}) {
    return Shimmer.fromColors(
      baseColor: EchoColors.line.withValues(alpha: 0.85),
      highlightColor: EchoColors.canvas,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: EchoColors.line,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class EchoHeroSkeleton extends StatelessWidget {
  const EchoHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: EchoColors.heroDark.withValues(alpha: 0.5),
      highlightColor: EchoColors.heroLight.withValues(alpha: 0.35),
      child: Container(
        height: 132,
        padding: const EdgeInsets.all(EchoSpacing.lg),
        decoration: BoxDecoration(
          color: EchoColors.heroDark.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(EchoRadii.hero),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 140,
              height: 14,
              decoration: BoxDecoration(
                color: EchoColors.heroDark,
                borderRadius: BorderRadius.circular(EchoRadii.pill),
              ),
            ),
            const SizedBox(height: EchoSpacing.sm),
            Container(
              width: double.infinity,
              height: 36,
              decoration: BoxDecoration(
                color: EchoColors.heroDark,
                borderRadius: BorderRadius.circular(EchoRadii.sm),
              ),
            ),
            const Spacer(),
            Container(
              width: 200,
              height: 12,
              decoration: BoxDecoration(
                color: EchoColors.heroDark,
                borderRadius: BorderRadius.circular(EchoRadii.pill),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EchoStoriesSkeleton extends StatelessWidget {
  const EchoStoriesSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        4,
        (i) => Padding(
          padding: EdgeInsets.only(right: i == 3 ? 0 : EchoSpacing.sm),
          child: Column(
            children: [
              EchoSkeleton.circle(size: 68),
              const SizedBox(height: 6),
              EchoSkeleton.box(width: 52, height: 10, borderRadius: EchoRadii.pill),
            ],
          ),
        ),
      ),
    );
  }
}

class EchoFeedTabsSkeleton extends StatelessWidget {
  const EchoFeedTabsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return EchoSkeleton.box(
      width: double.infinity,
      height: 44,
      borderRadius: EchoRadii.pill,
    );
  }
}

class EchoFeedGridSkeleton extends StatelessWidget {
  const EchoFeedGridSkeleton({super.key});

  static const _heights = [180.0, 240.0, 200.0, 260.0, 190.0, 220.0];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.screenH),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  EchoSkeleton.box(
                    width: double.infinity,
                    height: _heights[i * 2],
                    borderRadius: EchoRadii.lg,
                  ),
                  if (i < 2) const SizedBox(height: EchoSpacing.sm),
                ],
              ],
            ),
          ),
          const SizedBox(width: EchoSpacing.sm),
          Expanded(
            child: Column(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  EchoSkeleton.box(
                    width: double.infinity,
                    height: _heights[i * 2 + 1],
                    borderRadius: EchoRadii.lg,
                  ),
                  if (i < 2) const SizedBox(height: EchoSpacing.sm),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EchoProfileHeroSkeleton extends StatelessWidget {
  const EchoProfileHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: EchoColors.line.withValues(alpha: 0.85),
      highlightColor: EchoColors.canvas,
      child: Container(
        padding: const EdgeInsets.all(EchoSpacing.lg),
        decoration: BoxDecoration(
          color: EchoColors.line,
          borderRadius: BorderRadius.circular(EchoRadii.hero),
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: EchoColors.line,
                borderRadius: BorderRadius.circular(EchoRadii.md),
              ),
            ),
            const SizedBox(width: EchoSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 120,
                    height: 22,
                    decoration: BoxDecoration(
                      color: EchoColors.line,
                      borderRadius: BorderRadius.circular(EchoRadii.pill),
                    ),
                  ),
                  const SizedBox(height: EchoSpacing.sm),
                  Row(
                    children: [
                      Container(
                        width: 80,
                        height: 28,
                        decoration: BoxDecoration(
                          color: EchoColors.line,
                          borderRadius: BorderRadius.circular(EchoRadii.pill),
                        ),
                      ),
                      const SizedBox(width: EchoSpacing.sm),
                      Container(
                        width: 70,
                        height: 28,
                        decoration: BoxDecoration(
                          color: EchoColors.line,
                          borderRadius: BorderRadius.circular(EchoRadii.pill),
                        ),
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
}

class EchoFeatureGridSkeleton extends StatelessWidget {
  const EchoFeatureGridSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: EchoSkeleton.box(width: double.infinity, height: 100)),
            const SizedBox(width: EchoSpacing.sm),
            Expanded(child: EchoSkeleton.box(width: double.infinity, height: 100)),
          ],
        ),
        const SizedBox(height: EchoSpacing.sm),
        Row(
          children: [
            Expanded(child: EchoSkeleton.box(width: double.infinity, height: 100)),
            const SizedBox(width: EchoSpacing.sm),
            Expanded(child: EchoSkeleton.box(width: double.infinity, height: 100)),
          ],
        ),
      ],
    );
  }
}

class EchoMemoryListSkeleton extends StatelessWidget {
  const EchoMemoryListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.screenH),
      child: Column(
        children: List.generate(
          4,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: EchoSpacing.sm),
            child: EchoSkeleton.box(width: double.infinity, height: 88, borderRadius: EchoRadii.lg),
          ),
        ),
      ),
    );
  }
}

class EchoConnectListSkeleton extends StatelessWidget {
  const EchoConnectListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.screenH),
      child: Column(
        children: List.generate(
          3,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: EchoSpacing.sm),
            child: Row(
              children: [
                EchoSkeleton.circle(size: 44),
                const SizedBox(width: EchoSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EchoSkeleton.box(width: 120, height: 14, borderRadius: EchoRadii.pill),
                      const SizedBox(height: 6),
                      EchoSkeleton.box(width: 80, height: 10, borderRadius: EchoRadii.pill),
                    ],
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
