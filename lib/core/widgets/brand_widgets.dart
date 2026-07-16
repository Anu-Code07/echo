import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter/services.dart';

import '../config/app_assets.dart';
import '../motion/echo_motion.dart';
import '../theme/echo_colors.dart';
import '../theme/echo_spacing.dart';
import '../theme/echo_typography.dart';
import 'echo_brand_name.dart';

enum MascotVariant { icon, hero, splash }

class EchoMascot extends StatelessWidget {
  const EchoMascot({
    super.key,
    this.variant = MascotVariant.icon,
    this.size = 72,
    this.rounded = true,
  });

  final MascotVariant variant;
  final double size;
  final bool rounded;

  String get _asset => switch (variant) {
        MascotVariant.icon => AppAssets.appIcon,
        MascotVariant.hero => AppAssets.onboardingHero,
        MascotVariant.splash => AppAssets.splashArt,
      };

  @override
  Widget build(BuildContext context) {
    final isScene = variant != MascotVariant.icon;
    final width = isScene ? size * 1.35 : size;
    final height = size;

    return ClipRRect(
      borderRadius: rounded ? BorderRadius.circular(size / 4) : BorderRadius.zero,
      child: Image.asset(
        _asset,
        width: width,
        height: height,
        fit: isScene ? BoxFit.contain : BoxFit.cover,
      ),
    );
  }
}

class EchoLogo extends StatelessWidget {
  const EchoLogo({
    super.key,
    this.size = LogoSize.md,
    this.tone = LogoTone.dark,
    this.showWordmark = true,
  });

  final LogoSize size;
  final LogoTone tone;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final mascotSize = switch (size) {
      LogoSize.sm => 28.0,
      LogoSize.md => 40.0,
      LogoSize.lg => 56.0,
    };

    final brandSize = switch (size) {
      LogoSize.sm => BrandNameSize.compact,
      LogoSize.md => BrandNameSize.display,
      LogoSize.lg => BrandNameSize.hero,
    };

    final textColor = tone == LogoTone.light ? EchoColors.canvas : EchoColors.ink;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        EchoMascot(variant: MascotVariant.icon, size: mascotSize),
        if (showWordmark) ...[
          const SizedBox(width: EchoSpacing.sm),
          EchoBrandName(size: brandSize, color: textColor),
        ],
      ],
    );
  }
}

enum LogoSize { sm, md, lg }

enum LogoTone { dark, light }

/// Premium launch screen — minimal motion, rich depth, no gimmicks.
class BrandSplash extends StatefulWidget {
  const BrandSplash({super.key, this.subtitle = 'Your life, remembered.'});

  final String subtitle;

  @override
  State<BrandSplash> createState() => _BrandSplashState();
}

class _BrandSplashState extends State<BrandSplash> {
  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: EchoColors.heroDeep,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EchoColors.heroDeep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment(-0.2, -1),
                end: Alignment(0.6, 1.2),
                colors: [
                  Color(0xFF4F46E5),
                  Color(0xFF3730A3),
                  Color(0xFF1E1B4B),
                ],
                stops: [0.0, 0.45, 1.0],
              ),
            ),
          ),
          Positioned(
            top: -80,
            right: -40,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: EchoColors.heroLight.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -30,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: EchoColors.fab.withValues(alpha: 0.1),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.xxxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MascotFrame()
                      .animate()
                      .fadeIn(duration: 500.ms, curve: EchoMotion.smooth)
                      .scale(
                        begin: const Offset(0.94, 0.94),
                        end: const Offset(1, 1),
                        duration: 600.ms,
                        curve: EchoMotion.spring,
                      ),
                  const SizedBox(height: EchoSpacing.xxl),
                  const EchoBrandName(size: BrandNameSize.hero, color: EchoColors.canvas)
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 450.ms),
                  const SizedBox(height: EchoSpacing.sm),
                  Text(
                    widget.subtitle,
                    textAlign: TextAlign.center,
                    style: EchoTypography.body(
                      color: EchoColors.canvas.withValues(alpha: 0.62),
                    ).copyWith(
                      fontSize: 15,
                      letterSpacing: 0.3,
                      fontWeight: FontWeight.w500,
                    ),
                  ).animate().fadeIn(delay: 320.ms, duration: 450.ms),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 48,
            child: Center(
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: EchoColors.canvas.withValues(alpha: 0.35),
                ),
              ).animate(onPlay: (c) => c.repeat()).fadeIn(delay: 500.ms, duration: 400.ms),
            ),
          ),
        ],
      ),
    );
  }
}

class _MascotFrame extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(36),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
          BoxShadow(
            color: EchoColors.heroLight.withValues(alpha: 0.15),
            blurRadius: 24,
            spreadRadius: -4,
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: EchoColors.canvas.withValues(alpha: 0.08), width: 1),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              EchoColors.heroDark.withValues(alpha: 0.6),
              EchoColors.heroDeep.withValues(alpha: 0.9),
            ],
          ),
        ),
        child: const EchoMascot(variant: MascotVariant.icon, size: 120, rounded: true),
      ),
    );
  }
}
