import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/motion/echo_motion.dart';
import '../../../../core/theme/echo_colors.dart';
import '../../../../core/theme/echo_radii.dart';
import '../../../../core/theme/echo_shadows.dart';
import '../../../../core/theme/echo_spacing.dart';
import '../../../../core/theme/echo_typography.dart';
import '../../../../core/widgets/brand_widgets.dart';
import '../../../../core/widgets/echo_blobs.dart';
import '../../../../core/widgets/echo_card.dart';
import '../../../../core/widgets/echo_skeleton.dart';
import '../../../../core/widgets/echo_text.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../feed/presentation/bloc/profile_bloc.dart';
import '../../../stories/presentation/bloc/story_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) =>
          current is ProfileLoaded && current.message != null && previous is ProfileLoaded && previous.message != current.message,
      listener: (context, state) {
        if (state is! ProfileLoaded || state.message == null) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.message!),
            behavior: SnackBarBehavior.floating,
            backgroundColor: state.message!.contains('updated') || state.message!.contains('removed')
                ? EchoColors.hero
                : const Color(0xFFDC2626),
          ),
        );
      },
      child: Scaffold(
        backgroundColor: EchoColors.soft,
        body: Stack(
          children: [
            const EchoBlobField(
              blobs: [
                EchoBlobSpec(color: Color(0x59FFE566), size: 120, top: -20, right: -30),
                EchoBlobSpec(color: Color(0x47FFB8D0), size: 90, top: 180, left: -40),
                EchoBlobSpec(color: Color(0x59C8F0A0), size: 70, bottom: 180, right: 10),
              ],
            ),
            SafeArea(
              child: BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, state) {
                  if (state is ProfileLoading) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.sm, EchoSpacing.screenH, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: const [
                          EchoProfileHeroSkeleton(),
                          SizedBox(height: EchoSpacing.md),
                          EchoText('Echo features', variant: EchoTextVariant.caption, color: EchoColors.mute),
                          SizedBox(height: EchoSpacing.sm),
                          Expanded(child: EchoFeatureGridSkeleton()),
                        ],
                      ),
                    );
                  }

                  final profile = switch (state) {
                    ProfileLoaded(:final profile) => profile,
                    _ => null,
                  };
                  final isUpdatingAvatar = state is ProfileLoaded && state.isUpdatingAvatar;
                  final name = profile?.displayName.trim().isNotEmpty == true ? profile!.displayName.trim() : 'Add your name';
                  final memories = profile?.memoryCount ?? 0;
                  final cities = profile?.citiesVisited ?? 0;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.sm, EchoSpacing.screenH, 100),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _CompactProfileHero(
                          name: name,
                          avatarUrl: profile?.avatarUrl,
                          isUpdating: isUpdatingAvatar,
                          memories: memories,
                          cities: cities,
                          onAvatarTap: () => _showAvatarOptions(context, profile?.avatarUrl != null),
                        ).animate().fadeIn().slideY(begin: 0.06, end: 0, curve: EchoMotion.spring),
                        const SizedBox(height: EchoSpacing.md),
                        BlocBuilder<StoryBloc, StoryState>(
                          builder: (context, storyState) {
                            final count = storyState is StoryLoaded ? storyState.ownStoryCount : 0;
                            final ownGroup = storyState is StoryLoaded ? storyState.ownGroup : null;
                            final nudge = storyState is StoryLoaded && storyState.highlightOwnStories && count > 0;

                            return _FeatureTile(
                              icon: LucideIcons.circle,
                              title: 'My stories',
                              subtitle: count == 0
                                  ? 'Add a story from Capture'
                                  : count == 1
                                      ? '1 story live — tap to watch'
                                      : '$count stories live — tap to watch',
                              tone: EchoTone.pink,
                              badge: count > 0 ? '$count' : null,
                              highlighted: nudge,
                              onTap: () {
                                context.read<StoryBloc>().add(const StoryHighlightDismissed());
                                if (ownGroup != null && ownGroup.hasActiveStories) {
                                  context.push('/story-viewer', extra: ownGroup);
                                  return;
                                }
                                context.go('/capture');
                              },
                            );
                          },
                        ),
                        const SizedBox(height: EchoSpacing.sm),
                        const EchoText('Echo features', variant: EchoTextVariant.caption, color: EchoColors.mute),
                        const SizedBox(height: EchoSpacing.sm),
                        GridView.count(
                          crossAxisCount: 2,
                          mainAxisSpacing: EchoSpacing.sm,
                          crossAxisSpacing: EchoSpacing.sm,
                          childAspectRatio: 1.05,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _FeatureTile(
                              icon: LucideIcons.scanLine,
                              title: 'Connect',
                              subtitle: 'Scan QR to add friends',
                              tone: EchoTone.hero,
                              onTap: () => context.push('/connect'),
                            ),
                            _FeatureTile(
                              icon: LucideIcons.globe,
                              title: 'Travel stats',
                              subtitle: 'Places & map',
                              tone: EchoTone.blue,
                              onTap: () => context.go('/map'),
                            ),
                            _FeatureTile(
                              icon: LucideIcons.heartHandshake,
                              title: 'Relationships',
                              subtitle: 'Shared moments',
                              tone: EchoTone.yellow,
                              onTap: () => context.go('/memories'),
                            ),
                            _FeatureTile(
                              icon: LucideIcons.sparkles,
                              title: 'AI Wrapped',
                              subtitle: 'Monthly highlights',
                              tone: EchoTone.mint,
                              onTap: () {},
                            ),
                          ],
                        ),
                        const SizedBox(height: EchoSpacing.lg),
                        EchoCard(
                          tone: EchoTone.canvas,
                          padding: const EdgeInsets.symmetric(horizontal: EchoSpacing.md, vertical: EchoSpacing.xs),
                          child: Column(
                            children: [
                              _SettingsRow(
                                icon: LucideIcons.camera,
                                title: 'Photo',
                                subtitle: profile?.avatarUrl != null ? 'Change photo' : 'Add photo',
                                trailing: _ProfileAvatarThumb(avatarUrl: profile?.avatarUrl, size: 36),
                                onTap: isUpdatingAvatar ? null : () => _showAvatarOptions(context, profile?.avatarUrl != null),
                              ),
                              Divider(height: 1, color: EchoColors.ink.withValues(alpha: 0.06)),
                              _SettingsRow(
                                icon: LucideIcons.user,
                                title: 'Display name',
                                subtitle: name,
                                onTap: () => _showDisplayNameEditor(context, name),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: EchoSpacing.sm),
                        EchoPressable(
                          onTap: () => context.read<AuthBloc>().add(const AuthSignOutRequested()),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: EchoColors.canvas,
                              borderRadius: BorderRadius.circular(EchoRadii.pill),
                              border: Border.all(color: EchoColors.line),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(LucideIcons.logOut, size: 16),
                                SizedBox(width: 8),
                                EchoText('Sign out', variant: EchoTextVariant.button),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAvatarOptions(BuildContext context, bool hasAvatar) async {
    final choice = await showModalBottomSheet<_AvatarChoice>(
      context: context,
      backgroundColor: EchoColors.canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(EchoRadii.hero)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(EchoSpacing.screenH, EchoSpacing.md, EchoSpacing.screenH, EchoSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Profile photo', style: EchoTypography.title()),
              const SizedBox(height: EchoSpacing.md),
              _AvatarOptionTile(
                icon: LucideIcons.camera,
                label: 'Take photo',
                onTap: () => Navigator.pop(context, _AvatarChoice.camera),
              ),
              _AvatarOptionTile(
                icon: LucideIcons.image,
                label: 'Choose from gallery',
                onTap: () => Navigator.pop(context, _AvatarChoice.gallery),
              ),
              if (hasAvatar)
                _AvatarOptionTile(
                  icon: LucideIcons.trash2,
                  label: 'Remove photo',
                  destructive: true,
                  onTap: () => Navigator.pop(context, _AvatarChoice.remove),
                ),
            ],
          ),
        ),
      ),
    );

    if (!context.mounted || choice == null) return;

    switch (choice) {
      case _AvatarChoice.remove:
        context.read<ProfileBloc>().add(const ProfileAvatarRemoveRequested());
      case _AvatarChoice.camera:
        await _pickAndUpload(context, ImageSource.camera);
      case _AvatarChoice.gallery:
        await _pickAndUpload(context, ImageSource.gallery);
    }
  }

  Future<void> _pickAndUpload(BuildContext context, ImageSource source) async {
    final picked = await ImagePicker().pickImage(source: source, imageQuality: 85, maxWidth: 1200);
    if (!context.mounted || picked == null) return;
    context.read<ProfileBloc>().add(ProfileAvatarUpdateRequested(picked.path));
  }

  Future<void> _showDisplayNameEditor(BuildContext context, String currentName) async {
    final controller = TextEditingController(text: currentName == 'Add your name' ? '' : currentName);
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: EchoColors.canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(EchoRadii.hero)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            EchoSpacing.screenH,
            EchoSpacing.md,
            EchoSpacing.screenH,
            EchoSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Edit display name', style: EchoTypography.title()),
              const SizedBox(height: EchoSpacing.xs),
              Text(
                'Starts from your Google name — change it anytime.',
                style: EchoTypography.caption(color: EchoColors.mute),
              ),
              const SizedBox(height: EchoSpacing.md),
              TextField(
                controller: controller,
                autofocus: true,
                maxLength: 40,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  hintText: 'Your name',
                  filled: true,
                  fillColor: EchoColors.soft,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(EchoRadii.md),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: EchoSpacing.sm),
              EchoPressable(
                onTap: () {
                  final value = controller.text.trim();
                  if (value.isEmpty) return;
                  Navigator.pop(context, value);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: EchoColors.hero,
                    borderRadius: BorderRadius.circular(EchoRadii.pill),
                  ),
                  child: Text(
                    'Save name',
                    style: EchoTypography.button(color: EchoColors.canvas),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (!context.mounted || result == null || result.isEmpty) return;
    context.read<ProfileBloc>().add(ProfileDisplayNameUpdateRequested(result));
  }
}

enum _AvatarChoice { camera, gallery, remove }

class _CompactProfileHero extends StatelessWidget {
  const _CompactProfileHero({
    required this.name,
    required this.avatarUrl,
    required this.isUpdating,
    required this.memories,
    required this.cities,
    required this.onAvatarTap,
  });

  final String name;
  final String? avatarUrl;
  final bool isUpdating;
  final int memories;
  final int cities;
  final VoidCallback onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(EchoSpacing.md),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(EchoRadii.lg),
        gradient: LinearGradient(
          colors: [EchoColors.hero.withValues(alpha: 0.92), EchoColors.heroDark],
        ),
        boxShadow: EchoShadows.float,
      ),
      child: Row(
        children: [
          _ProfileAvatarButton(
            avatarUrl: avatarUrl,
            isUpdating: isUpdating,
            onTap: onAvatarTap,
            size: 64,
          ),
          const SizedBox(width: EchoSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: EchoTypography.title(color: EchoColors.canvas)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _HeroStatChip(value: '$memories', label: 'Memories'),
                    const SizedBox(width: 6),
                    _HeroStatChip(value: '$cities', label: 'Cities'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStatChip extends StatelessWidget {
  const _HeroStatChip({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: EchoColors.canvas.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(EchoRadii.pill),
      ),
      child: Text(
        '$value $label',
        style: EchoTypography.caption(color: EchoColors.canvas).copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.tone,
    required this.onTap,
    this.badge,
    this.highlighted = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final EchoTone tone;
  final VoidCallback onTap;
  final String? badge;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: onTap,
      scale: 0.97,
      child: EchoCard(
        tone: tone,
        padding: const EdgeInsets.all(EchoSpacing.md),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: -8,
              right: -8,
              child: EchoBlob(color: EchoColors.canvas.withValues(alpha: 0.35), size: 40),
            ),
            if (badge != null)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: highlighted ? EchoColors.lime : EchoColors.hero,
                    borderRadius: BorderRadius.circular(EchoRadii.pill),
                  ),
                  child: Text(
                    badge!,
                    style: EchoTypography.label(color: EchoColors.canvas).copyWith(fontSize: 11),
                  ),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: EchoColors.canvas.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(EchoRadii.sm),
                  ),
                  child: Icon(icon, size: 18, color: EchoColors.ink),
                ),
                const Spacer(),
                EchoText(title, variant: EchoTextVariant.title),
                EchoText(subtitle, variant: EchoTextVariant.caption, color: EchoColors.mute, maxLines: 2),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileAvatarButton extends StatelessWidget {
  const _ProfileAvatarButton({
    required this.avatarUrl,
    required this.isUpdating,
    required this.onTap,
    this.size = 80,
  });

  final String? avatarUrl;
  final bool isUpdating;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: isUpdating ? null : onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _ProfileAvatarThumb(avatarUrl: avatarUrl, size: size),
          if (isUpdating)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: EchoColors.ink.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(EchoRadii.lg),
                ),
                child: const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2, color: EchoColors.canvas),
                  ),
                ),
              ),
            )
          else
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: EchoColors.canvas,
                  shape: BoxShape.circle,
                  border: Border.all(color: EchoColors.hero, width: 2),
                ),
                child: const Icon(LucideIcons.camera, size: 14, color: EchoColors.hero),
              ),
            ),
        ],
      ),
    ).animate().scale(begin: const Offset(0.9, 0.9), end: const Offset(1, 1), curve: EchoMotion.spring);
  }
}

class _ProfileAvatarThumb extends StatelessWidget {
  const _ProfileAvatarThumb({required this.avatarUrl, required this.size});

  final String? avatarUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarUrl != null && avatarUrl!.isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(EchoRadii.lg),
      child: SizedBox(
        width: size,
        height: size,
        child: hasAvatar
            ? Image.network(
                avatarUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const EchoMascot(variant: MascotVariant.icon, size: 80),
              )
            : EchoMascot(variant: MascotVariant.icon, size: size),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return EchoPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: EchoSpacing.sm),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(EchoSpacing.sm),
              decoration: BoxDecoration(
                color: EchoColors.soft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: EchoColors.hero),
            ),
            const SizedBox(width: EchoSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  EchoText(title, variant: EchoTextVariant.title),
                  EchoText(subtitle, variant: EchoTextVariant.caption, color: EchoColors.mute, maxLines: 2),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: EchoSpacing.sm),
              trailing!,
            ] else if (onTap != null)
              Icon(LucideIcons.chevronRight, size: 18, color: EchoColors.mute.withValues(alpha: 0.7)),
          ],
        ),
      ),
    );
  }
}

class _AvatarOptionTile extends StatelessWidget {
  const _AvatarOptionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? const Color(0xFFDC2626) : EchoColors.ink;
    return EchoPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: EchoSpacing.sm),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: EchoSpacing.md),
            Text(label, style: EchoTypography.body(color: color)),
          ],
        ),
      ),
    );
  }
}