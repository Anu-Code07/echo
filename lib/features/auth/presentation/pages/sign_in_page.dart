import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_shadows.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/theme/echo_typography.dart';
import '../../../../core/widgets/brand_widgets.dart';
import '../../../../core/widgets/echo_brand_name.dart';
import '../../../../core/widgets/echo_text.dart';
import '../bloc/auth_bloc.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  var _googlePending = false;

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

  void _signInWithGoogle() {
    setState(() => _googlePending = true);
    context.read<AuthBloc>().add(const AuthGoogleSignInRequested());
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthAuthenticated) {
          _googlePending = false;
          context.go('/today');
        }
        if (state is AuthFailure) {
          setState(() => _googlePending = false);
        }
      },
      child: Scaffold(
        backgroundColor: EchoColors.heroDeep,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const _SignInBackdrop(),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(EchoSpacing.xs, EchoSpacing.sm, EchoSpacing.screenH, 0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        onPressed: () => context.canPop() ? context.pop() : context.go('/onboarding'),
                        icon: const Icon(LucideIcons.arrowLeft, color: EchoColors.canvas),
                        style: IconButton.styleFrom(
                          backgroundColor: EchoColors.canvas.withValues(alpha: 0.1),
                        ),
                      ),
                    ).animate().fadeIn().slideX(begin: -0.15, end: 0),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.xxxl),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const _SignInMascotFrame()
                              .animate()
                              .fadeIn(duration: 500.ms)
                              .scale(begin: const Offset(0.92, 0.92), end: const Offset(1, 1), curve: EchoMotion.spring),
                          const SizedBox(height: EchoSpacing.xxl),
                          const EchoBrandName(size: BrandNameSize.hero, color: EchoColors.canvas)
                              .animate()
                              .fadeIn(delay: 120.ms)
                              .slideY(begin: 0.08, end: 0, curve: EchoMotion.spring),
                          const SizedBox(height: EchoSpacing.sm),
                          Text(
                            'Your life, remembered.',
                            textAlign: TextAlign.center,
                            style: EchoTypography.body(color: EchoColors.canvas.withValues(alpha: 0.62)).copyWith(
                              fontSize: 15,
                              letterSpacing: 0.3,
                              fontWeight: FontWeight.w500,
                            ),
                          ).animate().fadeIn(delay: 200.ms),
                          const SizedBox(height: EchoSpacing.xxl),
                          const _SignInFeatureRow()
                              .animate()
                              .fadeIn(delay: 280.ms)
                              .slideY(begin: 0.06, end: 0, curve: EchoMotion.spring),
                        ],
                      ),
                    ),
                  ),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      final loading = state is AuthLoading;
                      final error = state is AuthFailure ? state.message : null;

                      return Container(
                        decoration: BoxDecoration(
                          color: EchoColors.canvas,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(EchoRadii.hero)),
                          boxShadow: EchoShadows.float,
                        ),
                        padding: EdgeInsets.fromLTRB(
                          EchoSpacing.screenH,
                          EchoSpacing.xxl,
                          EchoSpacing.screenH,
                          bottomInset + EchoSpacing.xl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const EchoText(
                              'Welcome in',
                              variant: EchoTextVariant.display,
                              textAlign: TextAlign.center,
                            ).animate().fadeIn(delay: 320.ms),
                            const SizedBox(height: EchoSpacing.xs),
                            const EchoText(
                              'Sign in once — then capture, share, and relive.',
                              variant: EchoTextVariant.body,
                              color: EchoColors.mute,
                              textAlign: TextAlign.center,
                            ).animate().fadeIn(delay: 360.ms),
                            const SizedBox(height: EchoSpacing.xl),
                            if (error != null) ...[
                              Container(
                                padding: const EdgeInsets.all(EchoSpacing.md),
                                decoration: BoxDecoration(
                                  color: EchoColors.pink.withValues(alpha: 0.35),
                                  borderRadius: BorderRadius.circular(EchoRadii.md),
                                ),
                                child: EchoText(error, variant: EchoTextVariant.body, color: EchoColors.ink),
                              ),
                              const SizedBox(height: EchoSpacing.md),
                            ],
                            if (_googlePending && loading) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: EchoSpacing.md,
                                  vertical: EchoSpacing.sm,
                                ),
                                decoration: BoxDecoration(
                                  color: EchoColors.soft,
                                  borderRadius: BorderRadius.circular(EchoRadii.pill),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: EchoColors.hero),
                                    ),
                                    SizedBox(width: EchoSpacing.sm),
                                    Flexible(
                                      child: EchoText(
                                        'Finish in your browser, then come back here',
                                        variant: EchoTextVariant.caption,
                                        color: EchoColors.mute,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: EchoSpacing.md),
                            ],
                            _GoogleSignInButton(
                              loading: loading,
                              onPressed: loading ? null : _signInWithGoogle,
                            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.08, end: 0, curve: EchoMotion.spring),
                            const SizedBox(height: EchoSpacing.md),
                            EchoText(
                              'We only use Google to verify it\'s you.',
                              variant: EchoTextVariant.caption,
                              color: EchoColors.mute.withValues(alpha: 0.85),
                              textAlign: TextAlign.center,
                            ).animate().fadeIn(delay: 440.ms),
                          ],
                        ),
                      ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.12, end: 0, curve: EchoMotion.spring);
                    },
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

class _SignInBackdrop extends StatelessWidget {
  const _SignInBackdrop();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-0.2, -1),
              end: Alignment(0.6, 1.2),
              colors: [Color(0xFF4F46E5), Color(0xFF3730A3), Color(0xFF1E1B4B)],
              stops: [0.0, 0.45, 1.0],
            ),
          ),
        ),
        Positioned(
          top: -70,
          right: -50,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: EchoColors.heroLight.withValues(alpha: 0.14),
            ),
          ),
        ),
        Positioned(
          bottom: 180,
          left: -40,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: EchoColors.lime.withValues(alpha: 0.08),
            ),
          ),
        ),
      ],
    );
  }
}

class _SignInMascotFrame extends StatelessWidget {
  const _SignInMascotFrame();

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
          border: Border.all(color: EchoColors.canvas.withValues(alpha: 0.08)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              EchoColors.heroDark.withValues(alpha: 0.6),
              EchoColors.heroDeep.withValues(alpha: 0.9),
            ],
          ),
        ),
        child: const EchoMascot(variant: MascotVariant.icon, size: 108, rounded: true),
      ),
    );
  }
}

class _SignInFeatureRow extends StatelessWidget {
  const _SignInFeatureRow();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: EchoSpacing.xs,
      runSpacing: EchoSpacing.xs,
      children: const [
        _FeatureChip(label: '24h feed', tone: EchoColors.yellow),
        _FeatureChip(label: 'Memories', tone: EchoColors.pink),
        _FeatureChip(label: 'One tap capture', tone: EchoColors.mint),
      ],
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.label, required this.tone});

  final String label;
  final Color tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(EchoRadii.pill),
        boxShadow: EchoShadows.soft,
      ),
      child: Text(
        label,
        style: EchoTypography.caption(color: EchoColors.ink).copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _GoogleSignInButton extends StatelessWidget {
  const _GoogleSignInButton({required this.loading, this.onPressed});

  final bool loading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: onPressed,
      child: AnimatedContainer(
        duration: EchoMotion.fast,
        height: 56,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: EchoColors.canvas,
          borderRadius: BorderRadius.circular(EchoRadii.pill),
          border: Border.all(color: EchoColors.line),
          boxShadow: EchoShadows.soft,
        ),
        child: loading && onPressed == null
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: EchoColors.hero),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: EchoColors.soft,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(LucideIcons.chrome, size: 16, color: EchoColors.ink),
                  ),
                  const SizedBox(width: EchoSpacing.sm),
                  Text(
                    'Continue with Google',
                    style: EchoTypography.button(color: EchoColors.ink),
                  ),
                ],
              ),
      ),
    );
  }
}
