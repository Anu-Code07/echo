import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../config/app_assets.dart';
import '../motion/echo_motion.dart';
import '../theme/echo_colors.dart';
import '../theme/echo_spacing.dart';
import '../theme/echo_typography.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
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

/// Full-bleed branded splash — holds for 1s then routes by auth.
class BrandSplash extends StatefulWidget {
  const BrandSplash({super.key, this.subtitle = 'Your life, remembered.'});

  final String subtitle;

  @override
  State<BrandSplash> createState() => _BrandSplashState();
}

class _BrandSplashState extends State<BrandSplash> {
  static const _hold = Duration(seconds: 1);
  static const _splashNavy = Color(0xFF050A2E);

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: _splashNavy,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );
    unawaited(_holdThenContinue());
  }

  Future<void> _holdThenContinue() async {
    await Future<void>.delayed(Duration.zero);
    if (!mounted) return;

    try {
      await Future.wait([
        Future<void>.delayed(_hold),
        _waitForAuthReady(),
      ]).timeout(const Duration(seconds: 4));
    } catch (_) {
      // Never block launch on auth/splash timing.
    }
    if (!mounted) return;
    _continueFromSplash();
  }

  void _continueFromSplash() {
    final auth = context.read<AuthBloc>().state;
    if (auth is AuthAuthenticated) {
      context.go('/today');
      return;
    }
    context.go('/onboarding');
  }

  Future<void> _waitForAuthReady() async {
    final bloc = context.read<AuthBloc>();
    if (bloc.state is! AuthInitial && bloc.state is! AuthLoading) return;

    await bloc.stream
        .firstWhere((s) => s is! AuthInitial && s is! AuthLoading)
        .timeout(const Duration(seconds: 8), onTimeout: () => bloc.state);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _splashNavy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.splashArt,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            filterQuality: FilterQuality.high,
            errorBuilder: (_, __, ___) => const SizedBox.expand(),
          ).animate().fadeIn(duration: 280.ms, curve: EchoMotion.smooth),
          Positioned(
            left: 0,
            right: 0,
            top: MediaQuery.paddingOf(context).top + EchoSpacing.xl,
            child: Column(
              children: [
                EchoBrandName(size: BrandNameSize.hero, color: EchoColors.canvas)
                    .animate()
                    .fadeIn(delay: 120.ms, duration: 400.ms),
                const SizedBox(height: EchoSpacing.xs),
                Text(
                  widget.subtitle,
                  textAlign: TextAlign.center,
                  style: EchoTypography.caption(
                    color: EchoColors.canvas.withValues(alpha: 0.7),
                  ).copyWith(letterSpacing: 0.4, fontSize: 14),
                ).animate().fadeIn(delay: 200.ms, duration: 400.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
