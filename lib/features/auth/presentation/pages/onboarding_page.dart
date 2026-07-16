import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/app_assets.dart';
import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/widgets/echo_button.dart';
import '../../../../core/widgets/echo_text.dart';
import '../widgets/onboarding_step_view.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  static const _steps = [
    (
      art: AppAssets.onboardingFeed,
      headline: 'A feed that remembers you.',
      description: 'Posts stay for 24 hours, then Echo turns them into chapters inside your timeline.',
      badge: '24h feed',
      body: 'Like stories — but they become memories, not ghosts.',
      accent: EchoColors.yellow,
    ),
    (
      art: AppAssets.onboardingCapture,
      headline: 'Capture fast. One-handed.',
      description: 'Photo, video, voice, captions, location — built for real life moments.',
      badge: 'Capture',
      body: 'Instagram-fast posting with Echo memory magic.',
      accent: EchoColors.mint,
    ),
    (
      art: AppAssets.onboardingMemories,
      headline: 'Stories, not screenshots.',
      description: 'Echo groups moments into beautiful events, so your day becomes a biography.',
      badge: 'AI chapters',
      body: 'Your timeline feels alive — playful, personal, forever.',
      accent: EchoColors.pink,
    ),
  ];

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
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    final clamped = index.clamp(0, _steps.length - 1);
    _controller.animateToPage(clamped, duration: EchoMotion.medium, curve: EchoMotion.smooth);
    setState(() => _index = clamped);
    EchoMotion.tap();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: EchoColors.heroDeep,
      body: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _steps.length,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (i) {
              setState(() => _index = i);
              EchoMotion.tap();
            },
            itemBuilder: (context, index) {
              final step = _steps[index];
              final isLast = index == _steps.length - 1;
              final isActive = index == _index;

              return Stack(
                fit: StackFit.expand,
                children: [
                  OnboardingStepView(
                    artAsset: step.art,
                    pageIndex: index,
                    isActive: isActive,
                    accent: step.accent,
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            EchoColors.heroDeep.withValues(alpha: 0),
                            EchoColors.heroDeep.withValues(alpha: 0.6),
                            EchoColors.heroDeep.withValues(alpha: 0.92),
                            EchoColors.heroDeep,
                          ],
                          stops: const [0.0, 0.35, 0.65, 1.0],
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(
                          EchoSpacing.screenH,
                          EchoSpacing.xxxl + EchoSpacing.md,
                          EchoSpacing.screenH,
                          bottomInset + EchoSpacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OnboardingCopyBlock(
                              badge: step.badge,
                              headline: step.headline,
                              description: step.description,
                              body: step.body,
                              pageIndex: index,
                              isActive: isActive,
                              accent: step.accent,
                            ),
                            const SizedBox(height: EchoSpacing.xxl),
                            EchoButton(
                              label: isLast ? 'Get started' : 'Next',
                              variant: EchoButtonVariant.white,
                              icon: LucideIcons.arrowRight,
                              onPressed: () => isLast ? context.go('/sign-in') : _goTo(index + 1),
                            ),
                            if (index > 0) ...[
                              const SizedBox(height: EchoSpacing.md),
                              Center(
                                child: TextButton(
                                  onPressed: () => _goTo(index - 1),
                                  style: TextButton.styleFrom(
                                    minimumSize: const Size(0, 40),
                                    padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.md),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: EchoText(
                                    'Back',
                                    variant: EchoTextVariant.caption,
                                    color: EchoColors.canvas.withValues(alpha: 0.75),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: EchoSpacing.sm),
                            Center(
                              child: TextButton(
                                onPressed: () => context.go('/sign-in'),
                                style: TextButton.styleFrom(
                                  minimumSize: const Size(0, 40),
                                  padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.md),
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: EchoText(
                                  isLast ? 'I already have an account' : 'Skip to sign in',
                                  variant: EchoTextVariant.caption,
                                  color: EchoColors.canvas.withValues(alpha: 0.55),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            top: MediaQuery.paddingOf(context).top + EchoSpacing.lg,
            left: EchoSpacing.screenH,
            right: EchoSpacing.screenH,
            child: IgnorePointer(
              child: Row(
                children: List.generate(_steps.length, (i) {
                  final active = i == _index;
                  return Expanded(
                    child: AnimatedContainer(
                      duration: EchoMotion.fast,
                      curve: EchoMotion.spring,
                      height: 4,
                      margin: EdgeInsets.only(right: i < _steps.length - 1 ? 6 : 0),
                      decoration: BoxDecoration(
                        color: active ? EchoColors.canvas : EchoColors.canvas.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(EchoRadii.pill),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
